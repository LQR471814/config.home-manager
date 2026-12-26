{ pkgs, ... }:
{
  programs.kitty = {
    enable = true;
    enableGitIntegration = true;
    autoThemeFiles = {
      dark = "Kanagawa-Paper-Ink";
      light = "Dayfox";
      noPreference = "Dayfox";
    };
    font = {
      package = pkgs.nerd-fonts.lilex;
      name = "Lilex Nerd Font";
      size = 12;
    };
    settings = {
      confirm_os_window_close = 0;
      clear_all_shortcuts = true;
    };
    keybindings = {
      "ctrl+0" = "send_text all \\u001b[48;5u";
      "ctrl+1" = "send_text all \\u001b[49;5u";
      "ctrl+2" = "send_text all \\u001b[50;5u";
      "ctrl+3" = "send_text all \\u001b[51;5u";
      "ctrl+4" = "send_text all \\u001b[52;5u";
      "ctrl+5" = "send_text all \\u001b[53;5u";
      "ctrl+6" = "send_text all \\u001b[54;5u";
      "ctrl+7" = "send_text all \\u001b[55;5u";
      "ctrl+8" = "send_text all \\u001b[56;5u";
      "ctrl+9" = "send_text all \\u001b[57;5u";
      "ctrl+tab" = "send_text all \\u001b[9;5u";
      "ctrl+shift+c" = "copy_to_clipboard";
      "ctrl+shift+v" = "paste_from_clipboard";
      "ctrl+equal" = "change_font_size all +1.0";
      "ctrl+minus" = "change_font_size all -1.0";
      "ctrl+shift+o" = "kitten hints --type url --program default";
      "ctrl+shift+y" = "kitten hints --type url --program @";
      "ctrl+shift+p" = "kitten hints --type url --program -";
      "ctrl+shift+f" = "search_scrollback";
    };
  };
}
