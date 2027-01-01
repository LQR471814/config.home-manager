{ config, lib, pkgs, ... }:
let
  cfg = config.services.hindsight-documents-sync;
  sync = pkgs.writeShellApplication {
    name = "hindsight-documents-sync";
    runtimeInputs = [
      pkgs.pandoc
      pkgs.libreoffice
    ];
    text = ''
      exec ${pkgs.python3}/bin/python3 ${./hindsight_documents_sync.py} "$@"
    '';
  };
in
{
  options.services.hindsight-documents-sync.roots = lib.mkOption {
    type = lib.types.listOf lib.types.str;
    default = [
      "${config.home.homeDirectory}/Documents/Archive"
      "${config.home.homeDirectory}/Documents/Skills"
      "${config.home.homeDirectory}/Documents/Infrastructure"
      "${config.home.homeDirectory}/Documents/Projects"
      "${config.home.homeDirectory}/Documents/Self"
    ];
    example = lib.literalExpression ''
      [
        "''${config.home.homeDirectory}/Documents/Archive"
        "/srv/shared/notes"
      ]
    '';
    description = ''
      Absolute paths of directories to sync into the Hindsight knowledge bank.
      Each must be a real (non-symlink) directory or the service fails.
    '';
  };

  config = {
    systemd.user.services.hindsight-documents-sync = {
      Unit = {
        Description = "Sync documents from configured roots to the local Hindsight knowledge bank";
        After = [ "podman-hindsight.service" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${sync}/bin/hindsight-documents-sync ${lib.escapeShellArgs cfg.roots}";
        StateDirectory = "hindsight-documents-sync";
        StateDirectoryMode = "0700";
        UMask = "0077";
        Nice = 10;
        TimeoutStartSec = "10min";
      };
    };

    systemd.user.timers.hindsight-documents-sync = {
      Unit.Description = "Sync the Hindsight document index every 15 minutes";
      Timer = {
        OnCalendar = "*:0/15";
        Persistent = true;
        AccuracySec = "1min";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  };
}
