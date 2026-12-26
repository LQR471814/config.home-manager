{
  pkgs,
  ...
}:
with pkgs;
{
  home.packages = [
    nodejs
    deno
    pnpm
    mermaid-cli

    marksman
    biome
    vtsls
    vscode-langservers-extracted
    tailwindcss-language-server
    svelte-language-server
  ];
}
