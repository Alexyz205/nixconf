# Rewrites Catppuccin Mocha hex values to the active palette. Upstream assets
# we do not control (bat tmTheme, Blender XML, FreeCAD QSS, Thunderbird XPI)
# stay valid and get recolored instead of forked.
{
  lib,
  pkgs,
  palette,
}:
let
  source = import ./catppuccin-mocha.nix;
  keys = builtins.attrNames source.raw;
  pairs = builtins.concatMap (k: [
    {
      from = "#${source.raw.${k}}";
      to = "#${palette.raw.${k}}";
    }
    {
      from = lib.toUpper "#${source.raw.${k}}";
      to = lib.toUpper "#${palette.raw.${k}}";
    }
  ]) keys;
  from = map (p: p.from) pairs;
  to = map (p: p.to) pairs;
in
{
  inherit from to;
  text = builtins.replaceStrings from to;
  sedArgs = lib.concatMapStringsSep " " (p: "-e ${lib.escapeShellArg "s|${p.from}|${p.to}|g"}") pairs;
  writeText = name: text: pkgs.writeText name (builtins.replaceStrings from to text);
}
