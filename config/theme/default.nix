# Active theme selector, single entry point for every themed module.
#
# Switch themes by changing the import below to ./catppuccin-mocha.nix (same
# API: semantic names, Catppuccin-compatible aliases, raw, base16).
#
# Wallpapers are a catalog (config/theme/wallpapers.nix), independent of the
# palette. `modules.wallpaper.desktop` and `modules.wallpaper.lock` pick names
# from `theme.wallpaperNames`; the defaults are below.
#
# Extra helpers:
#   theme.mkRecolor pkgs -> recolor upstream Catppuccin assets
let
  theme = import ./vice.nix;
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
