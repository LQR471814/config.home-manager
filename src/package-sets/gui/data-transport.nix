{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    firefox
    ungoogled-chromium
    thunderbird
    localsend
    legcord
    filezilla
    kdePackages
    ;
in
[
  firefox
  # tor-browser
  # qbittorrent-enhanced
  ungoogled-chromium
  thunderbird
  localsend
  legcord
  filezilla
  kdePackages.korganizer
]
