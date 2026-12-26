{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    julia-bin
  ];
}
