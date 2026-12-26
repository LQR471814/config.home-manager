{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    openssl
    libGL
    libnotify
    inotify-tools
  ];
}
