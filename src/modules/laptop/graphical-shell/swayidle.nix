_: {
  services.swayidle = {
    enable = true;
    events = {
      "before-sleep" = "/run/current-system/sw/bin/systemctl --user start hyprlock.service";
    };
    timeouts = [
      {
        timeout = 600;
        command = "/run/current-system/sw/bin/systemctl suspend";
      }
    ];
  };
}
