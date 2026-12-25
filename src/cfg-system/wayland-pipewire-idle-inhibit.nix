{ config, ... }:
{
  services.wayland-pipewire-idle-inhibit = {
    enable = true;
    systemdTarget = config.wayland.systemd.target;
    settings = {
      verbosity = "INFO";
      idle_inhibitor = "wayland";
    };
  };

  # The inhibitor does not reconnect when its PipeWire server restarts.
  systemd.user.services.wayland-pipewire-idle-inhibit.Unit.PartOf = [ "pipewire.service" ];
}
