# Language-agnostic editor tooling most repos want.
{ ... }:
{
  imports = [
    ../docker/devenv.nix
    ../json/devenv.nix
    ../lua/devenv.nix
    ../markdown/devenv.nix
    ../nix/devenv.nix
    ../shell/devenv.nix
    ../toml/devenv.nix
    ../yaml/devenv.nix
  ];
}
