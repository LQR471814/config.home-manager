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


def inventory(roots):
    def raise_error(error):
        raise error

    files = {}
    for source in roots:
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
                    abspath = p.as_posix()
                    data = p.read_bytes()
                    if (
                        st.st_size != len(data)
                        or st.st_mtime_ns != p.stat().st_mtime_ns
                    ):
                        raise OSError(f"File changed during scan: {abspath}")
                    files[abspath] = {
                        "path": abspath,
                        "folder": source.name,
                        "sha": digest(data),
                        "mtime": st.st_mtime,
                    }
    return files


def plan(files, remote, previous, absent):
    uploads, deletes = [], []
    state = dict(previous)
    for path, local in files.items():
        old = state.get(path)
        if old and old.get("missing"):
            old = state[path] = {k: old[k] for k in ("id", "path", "sha")}
        doc = remote.get(path)
        if doc is None:
            uploads.append(path)
        elif old and old["sha"] == local["sha"]:
            continue
        elif not old and (
            doc.get("updated_at")
            and local["mtime"] <= datetime.fromisoformat(doc["updated_at"]).timestamp()
        ):
            # Adopt exact paths already uploaded by the one-time import.
            state[path] = {"id": doc["document_id"], "path": path, "sha": local["sha"]}
        elif doc["status"] not in ("pending", "processing"):
            uploads.append(path)
    for path in previous.keys() - files.keys():
        if path not in remote:
            state.pop(path, None)
        elif path not in absent:
            state[path] = {k: previous[path][k] for k in ("id", "path", "sha")}
        elif remote[path]["status"] not in ("pending", "processing"):
            if previous[path].get("missing"):
                deletes.append(path)
            else:
                state[path] = dict(previous[path], missing=True)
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


def upload(files, ids, paths):
    boundary = uuid.uuid4().hex
    chunks, options = [], []
    for path in paths:
        local = files[path]
        abspath = local["path"]
        p = Path(abspath)
        body = p.read_bytes()
        if digest(body) != local["sha"]:
            raise OSError(f"File changed before upload: {abspath}")
        suffix = p.suffix.lower()
        filename = abspath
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
                "document_id": ids[path],
                "tags": [
                    "source:documents",
                    "folder:" + local["folder"].lower(),
                    "path:" + abspath,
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
    if set(result["document_ids"]) != {ids[path] for path in paths}:
        raise RuntimeError("Returned upload IDs do not match")


def save_state(path, state):
    temp = path.with_suffix(".tmp")
    temp.write_text(json.dumps(state, ensure_ascii=False))
    temp.replace(path)


def migrate(previous, all_remote, files, dry_run):
    """One-time move from ~/Documents-relative identities to absolute paths.

    Documents were originally keyed and tagged by their path relative to
    ~/Documents (e.g. `Skills/foo.md`). The sync now keys everything by the
    absolute path. The server cannot rename a document_id or PATCH this bank's
    tags, so migration re-ingests each file under its absolute-path identity and
    deletes the stale relative-path document. Runs once, recorded by a marker in
    the manifest; safe to interrupt and resume.
    """
    if previous.get("_schema") == 2:
        return previous, []
    base = Path.home() / "Documents"
    stale = []
    resolvable = 0
    for doc in all_remote.values():
        tags = doc["tags"]
        if "source:documents" not in tags:
            continue
        rels = [t[5:] for t in tags if t.startswith("path:")]
        if len(rels) != 1 or rels[0].startswith("/"):
            continue
        # Every old-scheme document is retired. When the file still resolves
        # under a configured root, the upload pass re-ingests it under its
        # absolute-path identity; otherwise it is simply dropped.
        stale.append(doc["document_id"])
        if (base / rels[0]).as_posix() in files:
            resolvable += 1
    print(
        f"migration: retiring {len(stale)} relative-path document(s); "
        f"{resolvable} re-ingest under absolute paths",
        flush=True,
    )
    if dry_run:
        return previous, []
    # Guard against a misconfigured root list silently deleting the whole bank:
    # a genuine path move re-ingests almost everything it retires.
    if len(stale) > 20 and resolvable < len(stale) * 0.9:
        raise RuntimeError(
            f"Refusing migration: only {resolvable} of {len(stale)} documents "
            f"resolve under the configured roots; check the root paths"
        )
    # Drop any manifest entries still keyed by the old relative path so the
    # upload pass re-ingests them under their absolute-path identity.
    state = {k: v for k, v in previous.items() if k.startswith("/")}
    return state, stale


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--dry-run", action="store_true")
    parser.add_argument(
        "roots",
        nargs="+",
        help="Absolute paths of directories to sync",
    )
    args = parser.parse_args()
    roots = [Path(r).expanduser() for r in args.roots]
    for r in roots:
        if not r.is_absolute():
            raise SystemExit(f"Root must be an absolute path: {r}")
    state_path = Path(os.environ["STATE_DIRECTORY"]) / "manifest.json"
    previous = json.loads(state_path.read_text()) if state_path.exists() else {}
    files = inventory(roots)
    all_remote = list_remote()
    previous, migrate_deletes = migrate(previous, all_remote, files, args.dry_run)
    remote = {}
    for doc in all_remote.values():
        doc_id = doc["document_id"]
        tags = doc["tags"]
        paths = [t[5:] for t in tags if t.startswith("path:")]
        if (
            len(paths) == 1
            and "source:documents" in tags
            and paths[0].startswith("/")
            and doc_id not in migrate_deletes
        ):
            path = paths[0]
            if path in remote:
                raise RuntimeError(f"Duplicate managed document for path: {path}")
            remote[path] = doc
    absent = set()
    for path in previous.keys() - files.keys():
        if path.startswith("_"):
            continue
        try:
            Path(path).lstat()
        except FileNotFoundError:
            absent.add(path)
    uploads, deletes, state = plan(
        files, remote, {k: v for k, v in previous.items() if not k.startswith("_")}, absent
    )
    print(
        f"{len(files)} eligible; {len(uploads)} upload(s), "
        f"{len(deletes) + len(migrate_deletes)} removal(s); "
        f"{sum(d['status'] == 'failed' for d in remote.values())} index failures",
        flush=True,
    )
    if args.dry_run:
        return
    # Retire stale relative-path documents before marking the schema migrated,
    # so an interrupted run re-lists and finishes the deletions next time.
    for doc_id in migrate_deletes:
        api("/documents/" + doc_id, method="DELETE")
    state["_schema"] = 2
    save_state(state_path, state)
    errors = 0
    # Reuse an existing remote id when replacing a known path so the ingest
    # overwrites in place; mint a fresh id for genuinely new files.
    ids = {}
    for path in uploads:
        doc = remote.get(path)
        ids[path] = doc["document_id"] if doc else "docs-" + digest(path.encode())
    # Cap each run; a large backlog shouldn't monopolize the local server.
    for i in range(0, min(len(uploads), 32), 4):
        batch = uploads[i : i + 4]
        try:
            upload(files, ids, batch)
        except (HTTPError, OSError, UnicodeError, subprocess.SubprocessError) as error:
            print(f"Batch failed, retrying individually: {error}", flush=True)
            successful = []
            for path in batch:
                try:
                    upload(files, ids, [path])
                    successful.append(path)
                except (
                    HTTPError,
                    OSError,
                    UnicodeError,
                    subprocess.SubprocessError,
                ) as item_error:
                    errors += 1
                    print(f"Upload failed: {path}: {item_error}", flush=True)
        else:
            successful = batch
        for path in successful:
            state[path] = {"id": ids[path], "path": path, "sha": files[path]["sha"]}
        save_state(state_path, state)
    if len(deletes) > 20:
        raise RuntimeError(
            "Refusing bulk deletion (more than 20 missing files); check the source folders"
        )
    for path in deletes:
        try:
            Path(path).lstat()
            continue
        except FileNotFoundError:
            pass
        api("/documents/" + state[path]["id"], method="DELETE")
        state.pop(path)
        save_state(state_path, state)
    if errors:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
