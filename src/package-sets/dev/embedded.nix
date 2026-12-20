{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    tio
    ;
in
[
  tio
]
