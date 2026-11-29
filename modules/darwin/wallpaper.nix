_:
let
  theme = import ../../config/theme;
in
{
  nixconf.modules.darwin.wallpaper =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.darwin.wallpaper = {
        enable = lib.mkEnableOption "macOS desktop wallpaper";
        desktop = lib.mkOption {
          type = lib.types.enum theme.wallpaperNames;
          default = theme.defaultWallpaper;
          description = "Wallpaper name from config/theme/wallpapers.nix.";
        };
      };

      config = lib.mkIf config.modules.darwin.wallpaper.enable {
        home-manager.users = lib.genAttrs [ config.system.primaryUser ] (_: {
          # desktoppr sets the macOS desktop picture; macOS also uses it for
          # the blurred lock screen.
          programs.desktoppr = {
            enable = true;
            settings = {
              picture = theme.wallpapers.${config.modules.darwin.wallpaper.desktop};
              scale = "fill";
              color = theme.raw.base;
            };
          };

          home.file = lib.mapAttrs' (
            name: source:
            lib.nameValuePair "Pictures/Wallpapers/${name}.jpg" {
              inherit source;
            }
          ) theme.wallpapers;
        });
      };
    };
}
