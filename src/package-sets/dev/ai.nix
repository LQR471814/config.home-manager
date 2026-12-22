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
    ;
in
[
  # claude-code
  # antigravity-fhs
  codex
  kiro-cli
  pi-coding-agent
  # upscayl-ncnn
]
