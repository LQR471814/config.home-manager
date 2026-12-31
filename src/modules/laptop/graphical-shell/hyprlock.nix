{
  pkgs,
  lib,
  ...
}:
{
  systemd.user.services.hyprlock = {
    Unit = {
      Description = "Hyprlock screen locker";
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      Type = "notify";
      NotifyAccess = "all";
      TimeoutStartSec = "4s";
      ExecStart = lib.getExe (
        pkgs.writeShellScriptBin "start-hyprlock" ''
          # Release swayidle's sleep hook only after River confirms the session lock.
          exec ${lib.getExe' pkgs.coreutils "stdbuf"} -oL /run/current-system/sw/bin/hyprlock \
            --verbose --immediate-render --no-fade-in > >(
            while IFS= read -r line; do
              if [[ $line == *'onLockLocked called'* ]]; then
                ${lib.getExe' pkgs.systemd "systemd-notify"} --ready
              fi
            done
          )
        ''
      );
    };
  };
}
