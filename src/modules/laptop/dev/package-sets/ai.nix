{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    camofox
    # upscayl-ncnn
  ];

  programs.hermes-agent = {
    enable = true;
    package = pkgs.hermes-agent;
    desktop = {
      enable = true;
      package = pkgs.hermes-agent.hermesDesktop;
    };
  };
  services.hermes-agent = {
    enable = true;
    gateway.enable = true;
  };
}
