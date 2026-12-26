{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    git
    git-lfs
    git-filter-repo
    git-credential-manager
    gh
    nix-prefetch-git
    lazygit
    meteor-git
    pre-commit
  ];
}
