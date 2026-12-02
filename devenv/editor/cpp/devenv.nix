# C/C++ editor tooling only. The compiler, cmake and python stay on the
# container image (vendor SDK); importing this module must never add a Nix
# stdenv, gcc or python that could shadow it on $PATH.
#
# codelldb and gdb are the debug adapters a repo can drive from nvim-dap; they
# are only binaries, so this module stays plugin-agnostic.
{ pkgs, ... }:
let
  codelldb = pkgs.writeShellScriptBin "codelldb" ''
    exec ${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter/codelldb "$@"
  '';
in
{
  packages = with pkgs; [
    clang-tools
    gdb
    codelldb
  ];
}
