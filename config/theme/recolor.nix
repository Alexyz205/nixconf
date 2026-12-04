# Rewrites upstream Catppuccin Mocha hex values to the active palette.
# Some upstream asset packs (FreeCAD QSS) only ship a Mocha build; remap its
# colors instead of forking the asset. The map below is the upstream Mocha
# source palette used only for that translation, not an active theme.
{
  lib,
  pkgs,
  palette,
}:
let
  source = {
    rosewater = "#f5e0dc";
    flamingo = "#f2cdcd";
    pink = "#f5c2e7";
    mauve = "#cba6f7";
    red = "#f38ba8";
    maroon = "#eba0ac";
    peach = "#fab387";
    yellow = "#f9e2af";
    green = "#a6e3a1";
    teal = "#94e2d5";
    sky = "#89dceb";
    sapphire = "#74c7ec";
    blue = "#89b4fa";
    lavender = "#b4befe";
    text = "#cdd6f4";
    subtext1 = "#bac2de";
    subtext0 = "#a6adc8";
    overlay2 = "#9399b2";
    overlay1 = "#7f849c";
    overlay0 = "#6c7086";
    surface2 = "#585b70";
    surface1 = "#45475a";
    surface0 = "#313244";
    base = "#1e1e2e";
    mantle = "#181825";
    crust = "#11111b";
  };
  keys = builtins.attrNames source;
  pairs = builtins.concatMap (k: [
    {
      from = source.${k};
      to = palette.${k};
    }
    {
      from = lib.toUpper source.${k};
      to = lib.toUpper palette.${k};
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
