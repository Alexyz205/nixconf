# Vice City dark palette. The exact GTA 6 logo gradient (and the Violet to
# pink sunset fallback) live in config/theme/gta-gradients.nix and are exposed
# as `gradient`/`gradients`. The accent roles below are the hand-tuned variants
# used across the system: sampled from that brand ramp, then adjusted so text
# and diffs stay readable on the dark surfaces.
#
# Two naming layers:
#   - semantic: bg, fg, accentPink, ... (canonical going forward)
#   - compat:   base, text, mauve, ...   (Catppuccin names the modules still use)
#
# `.<name>` returns the color WITH '#'; `.raw.<name>` returns it WITHOUT '#'.
let
  gradients = import ./gta-gradients.nix;
  logo = gradients.logo.colors;

  semantic = {
    bgDeep = "#0b0a14";
    bgDim = "#100e1c";
    bg = "#151222";

    surface0 = "#1f1a33";
    surface1 = "#2a2445";
    surface2 = "#362e57";

    outline = "#736b9a";
    outlineSubtle = "#5d5585";
    outlineStrong = "#8a82ae";

    fgSubtle = "#a49cc4";
    fgMuted = "#c2bbdd";
    fg = "#e8e4f8";

    accentRose = "#ffd9e8";
    accentCoral = "#ff9f8f";
    accentPink = "#ff6c9b";
    accentMagenta = "#e05ac8";
    accentPurple = "#b49bff";
    accentIndigo = "#5b8bf5";
    accentBlue = "#6fa2ff";
    accentSky = "#6fd6ff";
    accentCyan = "#43d6d0";
    accentMint = "#4fe0b0";
    accentGold = "#ffcf5c";
    accentOrange = "#ff9347";
    accentRed = "#ff5c7a";
    accentMaroon = "#c94f68";
  };

  compat = {
    rosewater = semantic.accentRose;
    flamingo = semantic.accentCoral;
    pink = semantic.accentPink;
    mauve = semantic.accentMagenta;
    red = semantic.accentRed;
    maroon = semantic.accentMaroon;
    peach = semantic.accentOrange;
    yellow = semantic.accentGold;
    green = semantic.accentMint;
    teal = semantic.accentCyan;
    sky = semantic.accentSky;
    sapphire = semantic.accentIndigo;
    blue = semantic.accentBlue;
    lavender = semantic.accentPurple;
    text = semantic.fg;
    subtext1 = semantic.fgMuted;
    subtext0 = semantic.fgSubtle;
    overlay2 = semantic.outlineStrong;
    overlay1 = semantic.outline;
    overlay0 = semantic.outlineSubtle;
    inherit (semantic) surface0 surface1 surface2;
    base = semantic.bg;
    mantle = semantic.bgDim;
    crust = semantic.bgDeep;
  };

  all = semantic // compat;
  raw = builtins.mapAttrs (_: c: builtins.substring 1 (builtins.stringLength c) c) all;
in
all
// {
  inherit raw;

  name = "Vice City";
  slug = "vice";
  polarity = "dark";

  inherit gradients;
  # Primary brand gradient, exact 32-stop GTA 6 logo sampling.
  gradient = logo;

  # base16 mapping for stylix, same structural slots as catppuccin-mocha.
  base16 = {
    base00 = raw.base;
    base01 = raw.surface0;
    base02 = raw.surface1;
    base03 = raw.overlay0;
    base04 = raw.subtext0;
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
