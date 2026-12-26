{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    ghc
    haskell-language-server
    cabal-install
  ];
}
