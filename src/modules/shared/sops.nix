{ HOME, pkgs, ... }: {
  home.packages = with pkgs; [
    sops
    age
  ];

  sops = {
    age = {
      generateKey = false;
      sshKeyPaths = [ ];
      keyFile = "${HOME}/.config/sops/age/keys.txt";
    };
    gnupg.sshKeyPaths = [ ];

    secrets = {
      ssh_homesrv_lqr471814 = {
        mode = "0400";
        sopsFile = ../../../secrets/id_homesrv_lqr471814;
        format = "binary";
      };
      ssh_homesrv_git = {
        mode = "0400";
        sopsFile = ../../../secrets/id_homesrv_git;
        format = "binary";
      };
      ssh_desktop = {
        mode = "0400";
        sopsFile = ../../../secrets/id_desktop;
        format = "binary";
      };
      ssh_microvm_pi = {
        mode = "0400";
        sopsFile = ../../../secrets/id_microvm_pi;
        format = "binary";
      };
      hermes_env = {
        mode = "0400";
        sopsFile = ../../../secrets/hermes.env;
        format = "dotenv";
      };
    };
  };
}
