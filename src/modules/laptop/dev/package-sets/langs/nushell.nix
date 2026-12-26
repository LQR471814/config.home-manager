{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    cross-stream
    # nu-lint
    nu-type-alias
    nu-type-fmt
    topiary-nushell
  ];
}
