{ pkgs, ... }:
let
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
  systemd.user.services.hindsight-documents-sync = {
    Unit = {
      Description = "Sync Documents/Archive and Documents/Skills to the local Hindsight knowledge bank";
      After = [ "podman-hindsight.service" ];
    };
    Service = {
      Type = "oneshot";
      ExecStart = "${sync}/bin/hindsight-documents-sync";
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
}
