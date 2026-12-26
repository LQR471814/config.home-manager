{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    # cloudflare-warp
    xray
    tun2socks
    socat
    netcat-openbsd
  ];
}
