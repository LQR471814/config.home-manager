{ prev, ... }:
let
  source = prev.hermes-src;
  system = prev.stdenv.hostPlatform.system;
  # The upstream Nix wrapper defaults to 0.0.0, which fails plugin version checks.
  hermesVersion = (fromTOML (builtins.readFile "${source}/pyproject.toml")).project.version;
  hermesPkgs = source.inputs.nixpkgs.legacyPackages.${system};
  # Hermes's Nix runtime is sealed. Add only the missing wheels; the
  # remaining dependencies are already supplied by its locked environment.
  hermesPluginWheel =
    pname: version: url: hash:
    hermesPkgs.python314Packages.buildPythonPackage {
      inherit pname version;
      format = "wheel";
      src = hermesPkgs.fetchurl { inherit url hash; };
      dontCheckRuntimeDeps = true;
    };
in
source.packages.${system}.default.override (upstream: {
  version = hermesVersion;
  # The Python wheel is built separately from the outer Hermes wrapper.
  callPackage = path: args:
    upstream.callPackage path (
      if toString path == "${source}/nix/python.nix" then
        args // {
          pythonSrc = hermesPkgs.applyPatches {
            name = "hermes-python-source-zip-timestamps";
            src = args.pythonSrc;
            patches = [ ./patches/hermes-zip-timestamps.patch ];
          };
        }
      else
        args
    );
  extraPythonPackages = [
    (hermesPluginWheel "hindsight-client" "1.4.1"
      "https://files.pythonhosted.org/packages/9f/f4/0e9ed5c563642e72fe4be0a167901b020e168136079e33afa6db2f8e9052/hindsight_client-1.4.1-py3-none-any.whl"
      "sha256-SivJPMX4T++MWI6LWmpo7ooQpW/digw5zXq6p8Iv3y8="
    )
    (hermesPluginWheel "hindsight-embed" "1.4.1"
      "https://files.pythonhosted.org/packages/41/88/d87900abd41fcf54814929a1bf371ff09d84d3f97e1a5971a4abc9dd9c7e/hindsight_embed-1.4.1-py3-none-any.whl"
      "sha256-AXk9t2OXMfzLUmAPHo6tl7nivgNqQeZRlF+wC5FWNIo="
    )
  ];
})
