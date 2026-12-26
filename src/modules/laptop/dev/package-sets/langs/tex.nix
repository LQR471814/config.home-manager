{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    mytexlive
    texlab
    ghostscript
    libtexprintf
    ltex-ls-plus
    tex-fmt
  ];
}
