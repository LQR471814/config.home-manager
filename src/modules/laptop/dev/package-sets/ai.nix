{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    hermes
    hermes.hermesDesktop
    camofox
    # upscayl-ncnn
  ];
}
