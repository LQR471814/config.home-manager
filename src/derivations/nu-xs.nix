{
  final,
  prev,

  busybox,
  cross-stream,
}:

derivation {
  name = "nu-xs";
  system = prev.stdenv.hostPlatform.system;
  builder = "${busybox}/bin/sh";
  args = [
    "-c"
    ''
      ${busybox}/bin/mkdir -p $out
      ${cross-stream}/bin/xs nu > $out/xs.nu 
    ''
  ];
}
