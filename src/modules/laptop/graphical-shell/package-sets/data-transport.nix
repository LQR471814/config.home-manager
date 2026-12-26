{ pkgs, ... }:
{
  home.packages = with pkgs; [
    firefox
    # tor-browser
    # qbittorrent-enhanced
    ungoogled-chromium
    thunderbird
    localsend
    legcord
    filezilla
  ];
}
