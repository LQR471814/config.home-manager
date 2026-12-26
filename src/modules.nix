{ pkgs, ... }@inputs:
let
  paths = pkgs.lib.filesystem.listFilesRecursive ./modules/;
  nix-paths = builtins.filter (path: pkgs.lib.hasSuffix ".nix" (toString path)) paths;
  package-sets = map (path: import "${path}" inputs) nix-paths;
in
{
  imports = builtins.concatLists package-sets;
  programs.bluetuith.enable = true;
}
