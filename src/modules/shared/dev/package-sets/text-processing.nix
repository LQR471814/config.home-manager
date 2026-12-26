{
  pkgs,
  ...
}:
let
  rga-rg-symlink = pkgs.runCommand "rga-rg-symlink" { } ''
    mkdir -p "$out/bin"
    ln -s ${pkgs.ripgrep-all}/bin/rga "$out/bin/rg"
  '';
in
with pkgs;
{
  home.packages = [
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
  ];
}
