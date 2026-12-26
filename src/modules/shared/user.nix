{
  HOME,
  pkgs,
  lib,
  ...
}:
{
  home = {
    # basic configuration
    username = "lqr471814";
    homeDirectory = HOME;
    stateVersion = "26.05";

    # env vars
    sessionVariables = {
      CC = lib.getExe' pkgs.clang "clang";
      GOBIN = "${HOME}/go/bin";
      CGO_ENABLED = "0";
    };

    sessionPath = [
      "${HOME}/bin"
      "${HOME}/go/bin"
      "${HOME}/.local/bin"
      "${HOME}/.cargo/bin"
    ];
    shell.enableNushellIntegration = true;
  };
}
