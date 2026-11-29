_:
let
  theme = import ../../config/theme;
in
{
  nixconf.modules.nixos.wallpaper =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.wallpaper = {
        enable = lib.mkEnableOption "Desktop and lock-screen wallpapers";
        desktop = lib.mkOption {
          type = lib.types.enum theme.wallpaperNames;
          default = theme.defaultWallpaper;
          description = "Wallpaper name from config/theme/wallpapers.nix used for the desktop and greeter.";
        };
        lock = lib.mkOption {
          type = lib.types.enum theme.wallpaperNames;
          default = theme.defaultLockWallpaper;
          description = "Wallpaper name from config/theme/wallpapers.nix used for the lock screen.";
        };
        desktopPath = lib.mkOption {
          type = lib.types.path;
          readOnly = true;
          default = theme.wallpapers.${config.modules.wallpaper.desktop};
          description = "Resolved path of the selected desktop wallpaper.";
        };
        lockPath = lib.mkOption {
          type = lib.types.path;
          readOnly = true;
          default = theme.wallpapers.${config.modules.wallpaper.lock};
          description = "Resolved path of the selected lock-screen wallpaper.";
        };
      };

      config = lib.mkIf config.modules.wallpaper.enable {
        stylix.image = lib.mkDefault config.modules.wallpaper.desktopPath;

        home-manager.users = lib.genAttrs config.modules.users.homeUsers (_: {
          home.file =
            lib.mapAttrs' (
              name: source:
              lib.nameValuePair "Pictures/Wallpapers/${name}.jpg" {
                inherit source;
              }
            ) theme.wallpapers
            // {
              "Pictures/Wallpapers/desktop.jpg".source = config.modules.wallpaper.desktopPath;
              "Pictures/Wallpapers/lock.jpg".source = config.modules.wallpaper.lockPath;
            };
        });
      };
    };
}
