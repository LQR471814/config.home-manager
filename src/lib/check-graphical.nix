# Heuristic lint for the dev / terminal / graphical-shell division.
#
# A module that configures a graphical-session option must live under a
# graphical-shell directory. This scans the source text of every module that
# is NOT under a graphical-shell directory and fails if it references a known
# graphical-session option prefix.
#
# This is a heuristic (a denylist of option prefixes), not a proof. It catches
# the common mistake of dropping a graphical module into shared/dev/terminal.
# See AGENTS.md.
let
  pkgs = import <nixpkgs> { };
  lib = pkgs.lib;

  # Option prefixes that imply a running Wayland/graphical session.
  graphicalPrefixes = [
    "wayland."
    "qt."
    "gtk."
    "dconf."
    "i18n.inputMethod"
    "home.pointerCursor"
    "xdg.mimeApps"
    "services.mako"
    "services.kanshi"
    "services.swayidle"
    "services.swaylock"
    "services.darkman"
    "services.cliphist"
    "services.wl-clip-persist"
    "services.wayland-pipewire-idle-inhibit"
    "services.network-manager-applet"
    "services.activitywatch"
  ];

  modulesRoot = ../modules;

  allNixFiles = builtins.filter (p: lib.hasSuffix ".nix" (toString p)) (
    lib.filesystem.listFilesRecursive modulesRoot
  );

  # Only modules that are NOT inside a graphical-shell directory are checked.
  nonGraphical = builtins.filter (p: !(lib.hasInfix "/graphical-shell/" (toString p))) allNixFiles;

  # A module violates if its source contains any graphical option prefix.
  violationsFor =
    path:
    let
      text = builtins.readFile path;
      hits = builtins.filter (prefix: lib.hasInfix prefix text) graphicalPrefixes;
    in
    map (prefix: "${toString path}: references graphical option `${prefix}`") hits;

  violations = lib.concatMap violationsFor nonGraphical;
in
if violations == [ ] then
  "check-graphical: ok (${toString (builtins.length nonGraphical)} modules scanned)\n"
else
  throw ''
    check-graphical: found graphical-session options outside graphical-shell/:

    ${lib.concatStringsSep "\n" violations}

    Move these modules under a graphical-shell/ directory, or if they do not
    require a graphical session, remove the offending option. See AGENTS.md.
  ''
