{ pkgs, ... }:
{
  packages = with pkgs; [
    marksman
    prettierd
    markdownlint-cli2
  ];
}
