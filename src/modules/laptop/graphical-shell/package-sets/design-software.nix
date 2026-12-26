{ pkgs, ... }:
{
  home.packages = with pkgs; [
    blender
    kdePackages.kdenlive
    gimp3
    inkscape
    scribus
    freecad
    calculix-ccx
    gmsh
    netgen
    kicad
    ltspice
  ];
}
