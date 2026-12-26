{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    rclone
    tree
    dust
    sshfs
    watchman
    file
  ];
}
