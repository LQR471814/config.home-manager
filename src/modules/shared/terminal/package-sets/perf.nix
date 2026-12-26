{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    btop
    powertop
  ];
}
