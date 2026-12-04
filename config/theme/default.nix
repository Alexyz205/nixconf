# Active theme selector, single entry point for every themed module.
#
# The system uses exactly one palette: Catppuccin Macchiato. Wallpapers are a
# catalog (config/theme/wallpapers.nix), independent of the palette.
# `modules.wallpaper.desktop` and `modules.wallpaper.lock` pick names from
# `theme.wallpaperNames`; the defaults are below. The GTA VI wallpaper catalog
# is kept as-is.
#
# Extra helpers:
#   theme.mkRecolor pkgs -> remap upstream Catppuccin Mocha assets to Macchiato
let
  theme = import ./catppuccin-macchiato.nix;
  wallpapers = import ./wallpapers.nix;
in
theme
// {
  inherit wallpapers;
  wallpaperNames = builtins.attrNames wallpapers;
  defaultWallpaper = "jason-and-lucia-01";
  defaultLockWallpaper = "jason-and-lucia-01";
  mkRecolor =
    pkgs:
    import ./recolor.nix {
      inherit pkgs;
      palette = theme;
      inherit (pkgs) lib;
    };
}
