{
  pkgs,
  ...
}:
{
  home.packages =
    with pkgs;
    [
      kubectl
      kind
      k9s
      bubblewrap

      # lazydocker
      # wineWowPackages.stable
      # winetricks
    ];
}
