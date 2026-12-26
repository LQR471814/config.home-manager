# Repository conventions

## Module organization

All home-manager modules live under `src/modules/` and are auto-discovered by
the `moduleFiles` helper in `flake.nix` (every `.nix` file under `src/modules`
is imported). Do not add explicit `imports` lists for these; just drop a file
in the right directory.

Modules are grouped by **session requirement**:

- `src/modules/graphical-shell/` — modules that require a running Wayland
  (graphical) session. Examples: compositor/session units, notification
  daemons, clipboard managers, display config, GUI input methods (fcitx5), GUI
  pinentry, Wayland launchers (tofi).
- `src/modules/terminal/` — modules that work in a headless/terminal
  environment and don't require a graphical session.
- `src/modules/dev/` — development tooling and configuration that doesn't
  require a graphical session.

Modules that don't fit any category (not session-specific, e.g. the syncthing
daemon) live at the top level of `src/modules/` rather than in a category
directory.

Rule of thumb: if it depends on a valid Wayland session, it belongs in
`graphical-shell/`. Anything in `dev`/`terminal` that starts to require a
graphical session should move into `graphical-shell/`.

Package sets live under `src/modules/<category>/package-sets/` and are ordinary
home-manager modules returning `{ home.packages = [ ... ]; }`.
