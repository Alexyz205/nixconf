# CMake editor tooling only (the cmake binary itself comes from the image).
# neocmakelsp is the Rust server LazyVim's cmake extra expects; gersemi is the
# formatter.
{ pkgs, ... }:
{
  packages = with pkgs; [
    gersemi
    neocmakelsp
  ];
}
