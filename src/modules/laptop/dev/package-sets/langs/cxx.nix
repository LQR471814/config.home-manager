{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    cmake
    gnumake
    pkg-config
    patchelf
    clang
    lld
    lldb
    libcxx
    clang-tools
    ccache
    arduino-language-server
    arduino-cli
    # bear
  ];
}
