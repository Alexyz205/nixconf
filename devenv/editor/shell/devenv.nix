{ pkgs, ... }:
{
  packages = with pkgs; [
    bash-language-server
    shfmt
    shellcheck
  ];
}
