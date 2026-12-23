{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    sops
    gnupg
    kdePackages
    pinentry-qt
    age
    ;
in
[
  sops
  gnupg
  kdePackages.kleopatra
  pinentry-qt
  age
]
