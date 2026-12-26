{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    tlaplus
  ];
}
