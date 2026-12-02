# vscode-langservers-extracted bundles the JSON, CSS, HTML and ESLint servers.
{ pkgs, ... }:
{
  packages = with pkgs; [
    vscode-langservers-extracted
  ];
}
