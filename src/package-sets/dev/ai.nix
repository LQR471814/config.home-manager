{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    # claude-code
    # antigravity-fhs
    codex
    kiro-cli
    pi-coding-agent
    hermes-cli
    hermes-desktop
    camofox
    ;
in
[
  # claude-code
  # antigravity-fhs
  codex
  kiro-cli
  pi-coding-agent
  hermes-cli
  hermes-desktop
  camofox
  # upscayl-ncnn
]
