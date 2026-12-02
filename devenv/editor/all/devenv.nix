# Every LSP/formatter/linter nixconf supports. Heavier than importing only the
# languages a repo actually uses, so prefer the specific modules when you can.
{ ... }:
{
  imports = [
    ../common/devenv.nix
    ../ansible/devenv.nix
    ../cmake/devenv.nix
    ../cpp/devenv.nix
    ../helm/devenv.nix
    ../python/devenv.nix
    ../terraform/devenv.nix
  ];
}
