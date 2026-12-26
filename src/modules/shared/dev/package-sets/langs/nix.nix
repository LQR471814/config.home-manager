{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    nixd
    nixfmt
    statix
    deadnix
    vulnix
  ];
}
