{ pkgs, ... }:
with pkgs;
{
  home.packages = [
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    hermes-cli
    hermes-desktop
    camofox
    # upscayl-ncnn
  ];
}
