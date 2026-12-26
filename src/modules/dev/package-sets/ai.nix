{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    pi-coding-agent
    hermes-cli
    hermes-desktop
    camofox
    # upscayl-ncnn
  ];
}
