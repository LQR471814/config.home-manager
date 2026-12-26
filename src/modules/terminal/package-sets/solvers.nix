{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    numbat
    libqalculate
    qucs-s
    ngspice
    rddlsim
    espresso-logic
  ];
}
