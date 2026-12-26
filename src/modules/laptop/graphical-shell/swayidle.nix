{
  pkgs,
  lib,
  ...
}:
{
  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "${lib.getExe' pkgs.swaylock "swaylock"} -f";
    };
    timeouts = [
      {
        timeout = 600;
        command = "/run/current-system/sw/bin/systemctl suspend";
      }
    ];
  };
}
