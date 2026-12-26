{ pkgs, ... }:
{
  home.packages = with pkgs; [
    keepassxc
    gnome-clocks
    libreoffice
    anki
    bambu-studio
    cheese
  ];
}
