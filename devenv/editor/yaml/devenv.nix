{ pkgs, ... }:
{
  packages = with pkgs; [
    actionlint
    yaml-language-server
    yamllint
  ];
}
