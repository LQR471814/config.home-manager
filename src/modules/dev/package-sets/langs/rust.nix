{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    cargo
    rustc
    rust-analyzer
  ];
}
