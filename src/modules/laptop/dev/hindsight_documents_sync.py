import argparse
import hashlib
import json
import mimetypes
import os
import subprocess
import tempfile
import uuid
from datetime import datetime
from pathlib import Path
from urllib.error import HTTPError
from urllib.request import ProxyHandler, Request, build_opener

BANK = "http://127.0.0.1:8888/v1/default/knowledge-banks/documents"
ROOTS = ("Archive", "Skills")
EXCLUDED = {"taxes", "receipts", "node_modules", "__pycache__", "site-packages"}
FORMATS = {
    ".md",
    ".txt",
    ".tex",
    ".pdf",
    ".docx",
    ".doc",
    ".xlsx",
    ".csv",
    ".tsv",
    ".odt",
    ".ods",
    ".odp",
    ".pptx",
    ".rst",
}
MAX_FILE = 24 * 1024**2
OPENER = build_opener(ProxyHandler({}))


def digest(data):
    return hashlib.sha256(data).hexdigest()


def inventory(root):
    def raise_error(error):
        raise error

    files = {}
    for sub in ROOTS:
        source = root / sub
        if not source.is_dir() or source.is_symlink():
            raise OSError(f"Expected local directory: {source}")
        for folder, dirs, names in os.walk(source, onerror=raise_error):
            dirs[:] = sorted(
                d
                for d in dirs
                if not d.startswith(".")
                and d.lower() not in EXCLUDED
                and not (Path(folder) / d).is_symlink()
            )
            for name in sorted(names):
                p = Path(folder) / name
                if (
                    name.startswith(".")
                    or p.suffix.lower() not in FORMATS
                    or p.is_symlink()
                    or not p.is_file()
                ):
                    continue
                st = p.stat()
                if 0 < st.st_size <= MAX_FILE:
                    rel = p.relative_to(root).as_posix()
                    data = p.read_bytes()
                    if (
                        st.st_size != len(data)
                        or st.st_mtime_ns != p.stat().st_mtime_ns
                    ):
                        raise OSError(f"File changed during scan: {rel}")
                    files["docs-" + digest(rel.encode())] = {
                        "path": rel,
                        "sha": digest(data),
                        "mtime": st.st_mtime,
                    }
    return files


def plan(files, remote, previous, absent):
    uploads, deletes = [], []
    state = dict(previous)
    for key, local in files.items():
        snapshot = {k: local[k] for k in ("path", "sha")}
        old = state.get(key)
        if old and old.get("missing"):
            old = state[key] = {k: old[k] for k in ("path", "sha")}
        doc = remote.get(key)
        if doc is None:
            uploads.append(key)
        elif old and old["sha"] == local["sha"]:
            continue
        elif not old and (
            doc.get("updated_at")
            and local["mtime"] <= datetime.fromisoformat(doc["updated_at"]).timestamp()
        ):
            # Adopt exact paths already uploaded by the one-time import.
            state[key] = snapshot
        elif doc["status"] not in ("pending", "processing"):
            uploads.append(key)
    for key in previous.keys() - files.keys():
        if key not in remote:
            state.pop(key, None)
        elif key not in absent:
            state[key] = {k: previous[key][k] for k in ("path", "sha")}
        elif remote[key]["status"] not in ("pending", "processing"):
            if previous[key].get("missing"):
                deletes.append(key)
            else:
                state[key] = dict(previous[key], missing=True)
    return uploads, deletes, state


def api(path="", data=None, ctype="application/json", method=None):
    req = Request(BANK + path, data, {"Content-Type": ctype}, method=method)
    with OPENER.open(req, timeout=40) as response:
        return json.load(response)


def list_remote():
    all_docs = {}
    while True:
        page = api(f"/documents?limit=100&offset={len(all_docs)}")
        rows = page["documents"]
        if any(d["document_id"] in all_docs for d in rows):
            raise RuntimeError(
                "Document list shifted during pagination; retry next run"
            )
        all_docs.update((d["document_id"], d) for d in rows)
        if len(all_docs) == page["total"]:
            return all_docs
        if not rows or len(all_docs) > page["total"]:
            raise RuntimeError("Incomplete document listing; retry next run")


def upload(root, files, keys):
    boundary = uuid.uuid4().hex
    chunks, options = [], []
    for key in keys:
        local = files[key]
        rel = local["path"]
        p = root / rel
        body = p.read_bytes()
        if digest(body) != local["sha"]:
            raise OSError(f"File changed before upload: {rel}")
        suffix = p.suffix.lower()
        filename = rel
        if suffix in {".tex", ".tsv"}:
            body = body.decode("utf-8-sig").encode()
            filename += ".txt"
        elif suffix == ".odt":
            body = subprocess.check_output(
                ["pandoc", "-f", "odt", "-t", "plain"], input=body, timeout=40
            )
            filename += ".txt"
        elif suffix in {".ods", ".odp", ".doc"}:
            with tempfile.TemporaryDirectory() as td:
                tmp = Path(td)
                src = tmp / ("input" + suffix)
                src.write_bytes(body)
                ext = {".ods": "xlsx", ".odp": "pptx", ".doc": "docx"}[suffix]
                subprocess.run(
                    [
                        "soffice",
                        "-env:UserInstallation=" + (tmp / "profile").as_uri(),
                        "--headless",
                        "--convert-to",
                        ext,
                        "--outdir",
                        td,
                        str(src),
                    ],
                    stdout=subprocess.DEVNULL,
                    timeout=40,
                    check=True,
                )
                body = (tmp / ("input." + ext)).read_bytes()
                filename += "." + ext
        media = mimetypes.guess_type(filename)[0] or "application/octet-stream"
        safe = (
            filename.replace('"', "%22")
            .replace("\n", "%0A")
            .replace("\r", "%0D")
            .replace("\\", "%5C")
        )
        chunks.extend(
            [
                f'--{boundary}\r\nContent-Disposition: form-data; name="files"; filename="{safe}"\r\nContent-Type: {media}\r\n\r\n'.encode(),
                body,
                b"\r\n",
            ]
        )
        options.append(
            {
                "document_id": key,
                "tags": [
                    "source:documents",
                    "folder:" + rel.split("/")[0].lower(),
                    "path:" + rel,
                ],
            }
        )
    chunks.extend(
        [
            f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\n\r\n'.encode(),
            json.dumps({"files": options}).encode(),
            f"\r\n--{boundary}--\r\n".encode(),
        ]
    )
    result = api(
        "/files/ingest", b"".join(chunks), "multipart/form-data; boundary=" + boundary
    )
    if set(result["document_ids"]) != set(keys):
        raise RuntimeError("Returned upload IDs do not match")


def save_state(path, state):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(state, ensure_ascii=False))
    temp.replace(path)


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()
    root = Path.home() / "Documents"
    state_path = Path(os.environ["STATE_DIRECTORY"]) / "manifest.json"
    previous = json.loads(state_path.read_text()) if state_path.exists() else {}
    files = inventory(root)
    all_remote = list_remote()
    remote = {}
    for key, doc in all_remote.items():
        tags = doc["tags"]
        paths = [t[5:] for t in tags if t.startswith("path:")]
        if (
            len(paths) == 1
            and "source:documents" in tags
            and key == "docs-" + digest(paths[0].encode())
        ):
            remote[key] = doc
        elif key in files:
            raise RuntimeError(f"Unmanaged document ID collision: {key}")
    absent = set()
    for key in previous.keys() - files.keys():
        path = root / previous[key]["path"]
        try:
            path.lstat()
        except FileNotFoundError:
            absent.add(key)
    uploads, deletes, state = plan(files, remote, previous, absent)
    print(
        f"{len(files)} eligible; {len(uploads)} upload(s), {len(deletes)} removal(s); "
        f"{sum(d['status'] == 'failed' for d in remote.values())} index failures",
        flush=True,
    )
    if args.dry_run:
        return
    save_state(state_path, state)
    errors = 0
    # Cap each run; a large backlog shouldn't monopolize the local server.
    for i in range(0, min(len(uploads), 32), 4):
        batch = uploads[i : i + 4]
        try:
            upload(root, files, batch)
        except (HTTPError, OSError, UnicodeError, subprocess.SubprocessError) as error:
            print(f"Batch failed, retrying individually: {error}", flush=True)
            successful = []
            for key in batch:
                try:
                    upload(root, files, [key])
                    successful.append(key)
                except (
                    HTTPError,
                    OSError,
                    UnicodeError,
                    subprocess.SubprocessError,
                ) as item_error:
                    errors += 1
                    print(
                        f"Upload failed: {files[key]['path']}: {item_error}", flush=True
                    )
        else:
            successful = batch
        for key in successful:
            state[key] = {k: files[key][k] for k in ("path", "sha")}
        save_state(state_path, state)
    if len(deletes) > 20:
        raise RuntimeError(
            "Refusing bulk deletion (more than 20 missing files); check the source folders"
        )
    for key in deletes:
        path = root / state[key]["path"]
        try:
            path.lstat()
            continue
        except FileNotFoundError:
            pass
        api("/documents/" + key, method="DELETE")
        state.pop(key)
        save_state(state_path, state)
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
