{ pkgs, ... }:
{
  packages = with pkgs; [
    lua-language-server
    luaPackages.luacheck
    stylua
  ];
}
