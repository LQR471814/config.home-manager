{
  config,
  pkgs,
  HOME,
  ...
}:
let
  backupDir = "${HOME}/Applications/hermes";
  backup = pkgs.writeShellApplication {
    name = "hermes-backup";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.unzip
    ];
    text = ''
      umask 077
      destination=${pkgs.lib.escapeShellArg backupDir}
      install -d -m 0700 -- "$destination"
      stage="''${STATE_DIRECTORY:?}"
      if [[ $(stat -c %d -- "$stage") != $(stat -c %d -- "$destination") ]]; then
        echo 'Hermes backup staging and destination must be on the same filesystem.' >&2
        exit 1
      fi

      archive="$stage/pending.zip"
      trap 'rm -f -- "$archive"' EXIT
      ${pkgs.hermes-agent}/bin/hermes backup --keep 0 --output "$archive"
      unzip -tqq "$archive"
      unzip -tqq "$archive" state.db
      chmod 0600 -- "$archive"
      mv --no-copy -fT -- "$archive" "$destination/hermes.zip"
      stat -c 'Verified Hermes backup: %n (%s bytes)' -- "$destination/hermes.zip"
    '';
  };
in
{
  # The existing Syncthing share is plural; keep the requested path as an alias.
  home.file."Application/hermes".source = config.lib.file.mkOutOfStoreSymlink backupDir;

  systemd.user.services.hermes-backup = {
    Unit.Description = "Back up Hermes Agent to the Syncthing Applications folder";
    Service = {
      Type = "oneshot";
      Environment = "HERMES_HOME=${HOME}/.hermes";
      ExecStart = "${backup}/bin/hermes-backup";
      StateDirectory = "hermes-backup";
      StateDirectoryMode = "0700";
      UMask = "0077";
      TimeoutStartSec = "10min";
    };
  };

  systemd.user.timers.hermes-backup = {
    Unit.Description = "Back up Hermes Agent daily";
    Timer = {
      OnCalendar = "*-*-* 22:00:00";
      Persistent = true;
      Unit = "hermes-backup.service";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
