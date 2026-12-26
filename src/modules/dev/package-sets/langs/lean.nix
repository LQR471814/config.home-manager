{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    elan
  ];
}
