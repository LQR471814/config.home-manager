{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    # pipx
    ruff
    uv
    ty
  ];
}
