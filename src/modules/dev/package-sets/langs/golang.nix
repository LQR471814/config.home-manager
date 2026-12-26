{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    go
    gopls
    templ
    sqlc
    buf
    atlas
    # reftools
    hugo
    openapi-generator-cli
  ];
}
