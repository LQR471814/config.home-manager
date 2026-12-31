{ pkgs, ... }:
{
  home.packages = with pkgs; [
    gnome-clocks
    libreoffice
    anki
    bambu-studio
    cheese
  ];
}
