# Repository conventions

## Module organization

All home-manager modules live under `src/modules/`. They are grouped on two
axes: **host** (outer) and **session requirement** (inner).

### Host axis (which machine)

- `src/modules/shared/` — applies to every host.
- `src/modules/laptop/` — laptop only (the graphical workstation).
- `src/modules/desktop/` — desktop only (a headless server; currently gets
  `shared/` plus whatever lands here).

Each `homeConfiguration` in `flake.nix` is built by `mkHost`, which imports
every `.nix` file under `src/modules/shared` plus every `.nix` file under its
own host directory. Do not add explicit `imports` lists for these; drop a file
in the right directory and it is picked up automatically.

### Session axis (what the module needs)

Within a host directory, group by whether the module needs a running Wayland
(graphical) session:

- `graphical-shell/` — requires a Wayland session. Compositor/session units,
  notification daemons, clipboard managers, display config, GUI input methods
  (fcitx5), GUI pinentry, Wayland launchers (tofi), theming (gtk/qt/darkman).
- `terminal/` — works headless; terminal tools (nushell, ssh, tmux, yazi).
- `dev/` — development tooling that works headless.

A module that needs no session and fits no category (e.g. the syncthing daemon,
or infra like `nix.nix` / `user.nix` / `sops.nix` / `home-files.nix`) lives at
the top level of its host directory, not in a session subdirectory.

Because the desktop is headless, it has no `graphical-shell/` directory;
anything graphical belongs under `laptop/graphical-shell/`.

Rule of thumb: if it depends on a valid Wayland session, it belongs in a
`graphical-shell/` directory. Anything in `dev`/`terminal`/`shared` that starts
to require a graphical session must move under `graphical-shell/`.

### Package sets

Package sets live under `<host>/<category>/package-sets/` and are ordinary
home-manager modules returning `{ home.packages = [ ... ]; }`. The lean dev set
(git, python, nix, text-processing, pi-coding-agent) is in
`shared/dev/package-sets/`; heavier language and GUI dev tooling is in
`laptop/dev/package-sets/`.

## Enforcing the session division

`make check-graphical` (part of `make lint`) runs
`src/lib/check-graphical.nix`, which scans every module outside a
`graphical-shell/` directory and fails if it references a known
graphical-session option prefix (e.g. `wayland.`, `services.mako`, `qt.`,
`gtk.`, `home.pointerCursor`).

This is a **heuristic denylist, not a proof**. Whether a program needs a
graphical session at runtime is undecidable from the Nix expression alone, so
the check only catches the common mistake of setting a graphical option in the
wrong place. Add new prefixes to the list as graphical modules are introduced.

## Purity

The flake evaluates purely: no `builtins.getEnv` / `readFile /etc/hostname`.
Host selection happens in the `Makefile` (`make switch` detects the hostname
and targets `.#lqr471814-<host>`), not during Nix evaluation. Keep it that way;
do not reintroduce impure reads.
