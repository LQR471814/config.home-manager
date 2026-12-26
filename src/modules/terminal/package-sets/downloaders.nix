{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    aria2
    yt-dlp
  ];
}
