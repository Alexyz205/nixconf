# Catppuccin Macchiato palette, single source of truth for every themed module.
# Mirrors pkgs.base16-schemes' catppuccin-macchiato and stylix's base16Scheme so
# the values stay in sync.
#
# `.<name>` returns the color WITH the leading '#' (themes/KDL/JSON).
# `.raw.<name>` returns it WITHOUT '#' (ghostty, hyprlock rgb(...)).
let
  colors = {
    rosewater = "#f4dbd6";
    flamingo = "#f0c6c6";
    pink = "#f5bde6";
    mauve = "#c6a0f6";
    red = "#ed8796";
    maroon = "#ee99a0";
    peach = "#f5a97f";
    yellow = "#eed49f";
    green = "#a6da95";
    teal = "#8bd5ca";
    sky = "#91d7e3";
    sapphire = "#7dc4e4";
    blue = "#8aadf4";
    lavender = "#b7bdf8";
    text = "#cad3f5";
    subtext1 = "#b8c0e0";
    subtext0 = "#a5adcb";
    overlay2 = "#939ab7";
    overlay1 = "#8087a2";
    overlay0 = "#6e738d";
    surface2 = "#5b6078";
    surface1 = "#494d64";
    surface0 = "#363a4f";
    base = "#24273a";
    mantle = "#1e2030";
    crust = "#181926";
  };
  raw = builtins.mapAttrs (_: c: builtins.substring 1 (builtins.stringLength c) c) colors;
in
colors
// {
  inherit raw;

  # base16 mapping matching base16-schemes' catppuccin-macchiato.yaml, so stylix
  # consumes the same palette without the base16-schemes dependency.
  base16 = {
    base00 = raw.base;
    base01 = raw.mantle;
    base02 = raw.surface0;
    base03 = raw.surface1;
    base04 = raw.surface2;
    base05 = raw.text;
    base06 = raw.rosewater;
    base07 = raw.lavender;
    base08 = raw.red;
    base09 = raw.peach;
    base0A = raw.yellow;
    base0B = raw.green;
    base0C = raw.teal;
    base0D = raw.blue;
    base0E = raw.mauve;
    base0F = raw.flamingo;
  };

  name = "Catppuccin Macchiato";
  slug = "catppuccin-macchiato";
  polarity = "dark";

  # Accent ramp for the wallpaper generator (bottom -> top).
  gradient = [
    "#f5a97f"
    "#f5bde6"
    "#c6a0f6"
    "#8aadf4"
  ];

  ansi = {
    inherit (raw)
      red
      green
      yellow
      blue
      ;
    black = raw.surface1;
    magenta = raw.pink;
    cyan = raw.teal;
    white = raw.subtext0;
    brightBlack = raw.surface2;
    brightRed = raw.red;
    brightGreen = raw.green;
    brightYellow = raw.yellow;
    brightBlue = raw.blue;
    brightMagenta = raw.pink;
    brightCyan = raw.teal;
    brightWhite = raw.subtext1;
  };
}
