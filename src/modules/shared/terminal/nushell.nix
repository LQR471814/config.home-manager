{
  config,
  pkgs,
  IS_LAPTOP,
  ...
}:
{
  programs.nushell =
    let
      inherit (pkgs)
        nushellPlugins
        nu_plugin_caldav
        nu-ai
        nu-xs
        ;
    in
    {
      enable = true;
      loadSessionVariables = true;
      settings = {
        show_banner = false;
        edit_mode = "vi";
        history = {
          file_format = "sqlite";
          max_size = 1000000;
          sync_on_enter = true;
          isolation = true;
        };
      };
      shellAliases = {
        lzg = "lazygit";
        lzd = "lazydocker";
        nvt = "tmux-spawn.nu --attach $env.PWD 'nvim .'";
        nnvt = "tmux-spawn.nu --attach $env.PWD 'nix develop --command nvim .'";
        shut = "sudo shutdown now -h";
        batchargefull = "sudo tlp setcharge 0 100";
        batcharge80 = "sudo tlp setcharge 0 80";
        batcharge40 = "sudo tlp setcharge 40 60";
        batcharge50 = "sudo tlp setcharge 40 50";
        batreset = "sudo tlp start";
        hmconf = "tmux-spawn.nu ~/.config/home-manager 'nvim ~/.config/home-manager' --attach";
        osconf = "tmux-spawn.nu ~/.config/nixos 'nvim ~/.config/nixos' --attach";
        nvconf = "tmux-spawn.nu ~/.config/nvim 'nvim ~/.config/nvim' --attach";
        ta = "tmux a";
        ndev = "nix develop --command fish";
        sbtop = "sudo (which btop | get 0.path)";
        wait-for = "systemd-inhibit --what idle --mode block --who $env.USER --why \"Manual idle inhibit\"";
        noidle = "systemd-inhibit --what idle --mode block --who $env.USER --why \"Manual idle inhibit\" sleep infinity";
        vpi = "ssh -t microvm_pi 'cd /home && pi'";
        vsh = "ssh -t microvm_pi 'cd /home && bash'";
      };
      plugins = [
        # nushellPlugins.polars
        nushellPlugins.query
        nu_plugin_caldav
      ];
      environmentVariables = config.home.sessionVariables;
      extraConfig =
        let
          PATH = builtins.concatStringsSep "\n" (map (x: "\"${x}\"") config.home.sessionPath);
          # vpn.nu is only provisioned on the laptop (where the VPN is enabled).
          vpnImport = pkgs.lib.optionalString IS_LAPTOP "use /etc/nushell/vpn.nu\n";
        in
        ''
          ${vpnImport}
          $env.PATH ++= [
          ${PATH}
          ]
          const NU_LIB_DIRS = $NU_LIB_DIRS ++ [
            "${nu-ai}"
            "${nu-xs}"
          ]

          def "lsmod table" [] {
            ^lsmod
            | lines
            | split column -r '\s+'
            | rename name size used_by_count used_by
            | slice 1..
          }

          # ctrl+tab autocomplete
          $env.config.keybindings ++= [
            {
              name: complete_hint_shift_tab
              modifier: CONTROL
              keycode: Tab
              mode: [emacs vi_normal vi_insert]
              event: { send: HistoryHintComplete }
            }
          ]

          # play a bell when command finishes
          $env.config.hooks.pre_prompt = (
            $env.config.hooks.pre_prompt
            | append {||
              if (($env.CMD_DURATION_MS | into int) * 1ms >= 3sec) {
                print -n "\u{7}"
              }
              $env.CMD_DURATION_MS = 0
            }
          )
          $env.config.rm.always_trash = true

          if $env.KITTY_WINDOW_ID? != null {
            alias ssh = ^kitten ssh
          }
        '';
    };
}
