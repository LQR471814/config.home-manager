{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    zulu
  ];
}
