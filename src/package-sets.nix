{ pkgs, ... }@ctx:
let
  paths = pkgs.lib.filesystem.listFilesRecursive ./package-sets;
  nix-paths = builtins.filter (path: pkgs.lib.hasSuffix ".nix" (toString path)) paths;
  package-sets = map (path: import "${path}" ctx) nix-paths;
in
{
  home.packages = builtins.concatLists package-sets;
  programs.bluetuith.enable = true;
}
