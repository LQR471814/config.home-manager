{ pkgs, config, ... }:
{
  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  services.hermes-agent = {
    enable = true;
    package = pkgs.hermes-agent;
    configFile = ./hermes-config.yaml;
    # Desktop still launches its own backend; no new user daemons.
    gateway.enable = false;
    backend.mode = "none";
    environmentFiles = [
      config.sops.secrets.hermes_env.path
    ];
  };
}
