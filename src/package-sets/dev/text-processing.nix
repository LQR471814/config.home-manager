{
  pkgs ? import <nixpkgs> { },
  ...
}:
let
  inherit (pkgs)
    cloc
    ripgrep-all
    fd
    ast-grep
    croc
    jq
    fzf
    tree-sitter
    htmlq
    gum
    charm-freeze
    datepicker
    topiary
    ;

  rga-rg-symlink = pkgs.runCommand "rga-rg-symlink" { } ''
    mkdir -p "$out/bin"
    ln -s ${ripgrep-all}/bin/rga "$out/bin/rg"
  '';
in
[
  rga-rg-symlink
  cloc
  ripgrep-all
  fd
  ast-grep
  croc
  jq
  fzf
  tree-sitter
  htmlq
  gum
  charm-freeze
  datepicker
  topiary
]
