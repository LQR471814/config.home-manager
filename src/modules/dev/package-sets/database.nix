{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    sqlite
    # redis
    trailbase
    sqls
    dbeaver-bin
    markdowndb
  ];
}
