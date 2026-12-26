{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    bash-language-server
  ];
}
