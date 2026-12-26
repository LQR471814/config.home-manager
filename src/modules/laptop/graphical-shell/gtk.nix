{
  USER,
  HOME,
  pkgs,
  ...
}:
let
  paths = import ../../../paths.nix { inherit USER HOME; };
in
{
  gtk = {
    enable = true;
    iconTheme = {
      name = "Papirus-Light";
      package = pkgs.papirus-icon-theme;
    };
    font.name = "IBM Plex Sans";
    gtk3.bookmarks = map (x: "file://${x}") [
      paths.home.downloads
      paths.home.documents
      paths.home.applications
      paths.home.school
      paths.home.notes
      paths.home.music
      paths.home.code
      "${paths.usb} USB"
      "${paths.virt_shared} Samba"
      "${paths.home.trash}/info Trash"
    ];
  };
}
