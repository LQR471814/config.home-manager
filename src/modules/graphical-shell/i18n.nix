{ pkgs, ... }:
{
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.addons =
      let
        inherit (pkgs)
          fcitx5-gtk
          libsForQt5
          kdePackages
          ;
      in
      [
        fcitx5-gtk
        libsForQt5.fcitx5-qt
        kdePackages.fcitx5-chinese-addons
      ];
  };

  home.sessionVariables = {
    GTK_IM_MODULE = "fcitx";
    QT_IM_MODULE = "fcitx";
    XMODIFIERS = "@im=fcitx";
    SDL_IM_MODULE = "fcitx";
  };
}
