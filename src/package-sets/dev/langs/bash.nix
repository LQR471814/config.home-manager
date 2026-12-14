{ pkgs, ... }:
let
  inherit (pkgs)
    bash-language-server
    ;
in
[
  bash-language-server
]
