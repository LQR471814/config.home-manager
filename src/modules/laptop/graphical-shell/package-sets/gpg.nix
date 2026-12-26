{
  pkgs,
  ...
}:
{
  home.packages = with pkgs; [
    gnupg
    kdePackages.kleopatra
    pinentry-qt
  ];
}
