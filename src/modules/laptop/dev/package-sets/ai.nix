{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    hermes-agent
    hermes-agent.hermesDesktop
    camofox
    # upscayl-ncnn
  ];
}
