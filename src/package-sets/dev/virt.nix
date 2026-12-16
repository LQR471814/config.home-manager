{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    kubectl
    kind
    k9s
    bubblewrap
    ;
in
[
  kubectl
  kind
  k9s
  bubblewrap

  # lazydocker
  # wineWowPackages.stable
  # winetricks
]
