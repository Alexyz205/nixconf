{ pkgs, ... }:
{
  # nixd is preferred over nil for NixOS/Home Manager option awareness; nixfmt
  # is the official RFC-style formatter, statix/deadnix the linters.
  packages = with pkgs; [
    deadnix
    nixd
    nixfmt
    statix
  ];
}
