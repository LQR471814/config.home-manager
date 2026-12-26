{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    pdf2svg
    ffmpeg
    imagemagick
    librsvg
    pandoc
    # sc-im
    # qpdf
    # openrefine

    unrar
    zip
  ];
}
