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
}
