{
  HOME,
  USER,
  lib,
  pkgs,
  ...
}:
let
  paths = import ../paths.nix { inherit HOME USER; };
  unzipMany = pkgs.writeShellApplication {
    name = "unzip-many";
    runtimeInputs = [
      pkgs.nushell
      pkgs.unzip
    ];
    text = ''
      exec nu --no-config-file "${../../home-files/bin/unzip-many}" "$@"
    '';
  };
in
{
  programs.yazi = {
    enable = true;
    plugins =
      let
        inherit (pkgs) yaziPlugins;
      in
      {
        inherit (yaziPlugins) bookmarks;
      };
    settings = {
      open.prepend_rules = [
        {
          mime = "application/zip";
          use = [
            "unzip"
            "extract"
            "reveal"
          ];
        }
        {
          mime = "folder/local";
          use = [
            "shell"
            "edit"
            "open"
            "reveal"
          ];
        }
      ];
      opener = {
        unzip = [
          {
            run = "${lib.getExe unzipMany} %s";
            block = false;
            orphan = false;
            desc = "Unzip the current file(s).";
          }
        ];
        open = [
          {
            run = "xdg-open %s1";
            desc = "Open with xdg.";
            block = false;
            orphan = true;
          }
        ];
        play = [
          {
            run = "mpv --keep-open=yes %s";
            desc = "Play file.";
            block = false;
            orphan = true;
          }
        ];
        edit = [
          {
            run = "nvim %s";
            desc = "Edit file.";
            block = true;
          }
        ];
        shell = [
          {
            run = "kitty -d %s1";
            desc = "Open directory in new terminal.";
            block = false;
            orphan = true;
          }
        ];
      };
    };
    keymap = {
      mgr.append_keymap = [
        {
          on = [
            "g"
            "a"
          ];
          run = "cd ${paths.home.applications}";
          desc = "Go to Applications";
        }
        {
          on = [
            "g"
            "n"
          ];
          run = "cd ${paths.home.notes}";
          desc = "Go to notes";
        }
        {
          on = [
            "g"
            "D"
          ];
          run = "cd ${paths.home.documents}";
          desc = "Go to Documents";
        }
        {
          on = [
            "g"
            "s"
          ];
          run = "cd ${paths.home.school}";
          desc = "Go to School";
        }
        {
          on = [
            "g"
            "S"
          ];
          run = "cd ${paths.virt_shared}";
          desc = "Go to virtual shared folder";
        }
        {
          on = [
            "g"
            "r"
          ];
          run = "cd ${paths.home.recruiting}";
          desc = "Go to Recruiting";
        }
        {
          on = [
            "g"
            "m"
          ];
          run = "cd ${paths.home.music}";
          desc = "Go to Music";
        }
        {
          on = [
            "g"
            "u"
          ];
          run = "cd ${paths.usb}";
          desc = "Go to USB devices.";
        }
      ];
      mgr.prepend_keymap = [
        {
          on = [
            "g"
            "c"
          ];
          run = "cd ${paths.home.code}";
          desc = "Go to Code";
        }
        {
          on = [ "m" ];
          run = "plugin bookmarks save";
          desc = "Save current position as a bookmark";
        }
        {
          on = [ "'" ];
          run = "plugin bookmarks jump";
          desc = "Jump to a bookmark";
        }
        {
          on = [
            "b"
            "d"
          ];
          run = "plugin bookmarks delete";
          desc = "Delete a bookmark";
        }
        {
          on = [
            "b"
            "D"
          ];
          run = "plugin bookmarks delete_all";
          desc = "Delete all bookmarks";
        }
        {
          on = [ "F" ];
          run = [
            "search_do --via=fd"
            "filter --smart"
          ];
          desc = "Find files using fd";
        }
      ];
    };
  };
}
