# terraform-ls is free; the Terraform CLI itself is unfree and stays in each
# repo's own devenv.nix (see examples/devenv.nix).
{ pkgs, ... }:
{
  packages = with pkgs; [
    terraform-ls
    tflint
  ];
}
