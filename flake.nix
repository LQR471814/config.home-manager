{
  description = "Home manager configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    wayland-pipewire-idle-inhibit = {
      url = "github:rafaelrc7/wayland-pipewire-idle-inhibit";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    libtexprintf = {
      url = "github:xbwwj/libtexprintf-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    xs = {
      url = "github:cablehead/xs";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nu-lint = {
      url = "github:wvhulle/nu-lint";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    topiary-nushell = {
      url = "github:blindFS/topiary-nushell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nu-type-alias = {
      url = "git+https://github.com/LQR471814/nu-type-alias.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nu_plugin_caldav = {
      url = "github:LQR471814/nu_plugin_caldav";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    marksman = {
      url = "github:LQR471814/marksman/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    pi-coding-agent = {
      url = "github:earendil-works/pi/stable";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    hermes-agent = {
      url = "github:LQR471814/hermes-agent";
    };
    camofox = {
      url = "github:LQR471814/camofox-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hs-decide = {
      url = "git+git://192.168.1.10:9418/hs-decide.git";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      unstable,
      home-manager,

      wayland-pipewire-idle-inhibit,
      libtexprintf,

      xs,
      nu-lint,
      nu_plugin_caldav,
      nu-type-alias,
      topiary-nushell,
      marksman,
      sops-nix,
      pi-coding-agent,
      hermes-agent,
      camofox,
      hs-decide,

      ...
    }:
    let
      system = "x86_64-linux";
      USER = "lqr471814";
      HOME = "/home/${USER}";
      SYSTEM_BIN = "/run/current-system/sw/bin";

      # Build a nixpkgs instance for a host. CUDA is enabled on the desktop only.
      mkPkgs =
        { cudaSupport }:
        import nixpkgs {
          inherit system;
          overlays = [
            (final: prev: {
              cross-stream = xs.packages.${system}.default;
              libtexprintf = libtexprintf.packages.${system}.default;
              nu-lint = nu-lint.packages.${system}.default;
              nu-type-alias = nu-type-alias.packages.${system}.default;
              nu-type-fmt = nu-type-alias.packages.${system}.nu-type-fmt;
              nu_plugin_caldav = nu_plugin_caldav.packages.${system}.default;
              topiary-nushell = topiary-nushell.packages.${system}.default;
              marksman = marksman.packages.${system}.default;
              pi-coding-agent = pi-coding-agent.packages.${system}.default;
              hermes-src = hermes-agent;
              camofox = camofox.packages.${system}.default;
            })
            (import ./src/overlays/derivations.nix)
            (import ./src/overlays/overrides.nix)
            (import ./src/overlays/unstable.nix {
              pkgs = import unstable {
                inherit system;
                config = {
                  inherit cudaSupport;
                  allowUnfree = true;
                };
              };
            })
          ];
          config = {
            inherit cudaSupport;
            allowUnfree = true;
            permittedInsecurePackages = [
              # TODO: temporary fix while
              # https://github.com/NixOS/nixpkgs/pull/572466 is still pending
              #
              # home-manager only sees permittedInsecurePackages here, see:
              # https://github.com/nix-community/home-manager/issues/4664
              "firefox-esr-140-bin-unwrapped-140.17.0esr"
            ];
          };
        };

      # Every .nix file under a modules directory is a home-manager module.
      modulesIn =
        dir:
        builtins.filter (path: pkgs.lib.hasSuffix ".nix" (toString path)) (
          pkgs.lib.filesystem.listFilesRecursive dir
        );

      # pkgs instance used for flake-level outputs (formatter, lint). Headless.
      pkgs = mkPkgs { cudaSupport = false; };

      # Build a home-manager configuration for a host. Each host gets the
      # shared modules plus its own host-specific modules.
      mkHost =
        {
          host,
          cudaSupport,
          extraModules ? [ ],
        }:
        let
          hostPkgs = mkPkgs { inherit cudaSupport; };
        in
        home-manager.lib.homeManagerConfiguration {
          pkgs = hostPkgs;
          extraSpecialArgs = {
            inherit
              system
              host
              HOME
              USER
              SYSTEM_BIN
              ;
            pkgs = hostPkgs;
            IS_LAPTOP = host == "laptop";
            IS_DESKTOP = host == "desktop";
            fix-pw = hostPkgs.callPackage ./src/lib/fix-pipewire.nix { };
          };
          modules = [
            sops-nix.homeManagerModules.sops
            hs-decide.homeManagerModules.default
          ]
          ++ extraModules
          ++ modulesIn ./src/modules/shared
          ++ modulesIn (./src/modules + "/${host}");
        };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      homeConfigurations = {
        lqr471814-laptop = mkHost {
          host = "laptop";
          cudaSupport = false;
          extraModules = [
            wayland-pipewire-idle-inhibit.homeModules.default
            hermes-agent.homeManagerModules.default
          ];
        };
        lqr471814-desktop = mkHost {
          host = "desktop";
          cudaSupport = true;
        };
      };
    };
}
