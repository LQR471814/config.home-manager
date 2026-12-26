{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    racket
  ];
}
