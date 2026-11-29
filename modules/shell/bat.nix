_:
let
  theme = import ../../config/theme;
  mkBatCfg = pkgs: {
    enable = true;
    config.theme = theme.name;
    themes."${theme.name}".src = (theme.mkRecolor pkgs).writeText "${theme.slug}.tmTheme" (
      builtins.readFile (../../config/bat/themes + "/Catppuccin Mocha.tmTheme")
    );
  };
in
{
  nixconf.modules.nixos.bat =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.bat.enable = lib.mkEnableOption "Bat";
      config = lib.mkIf config.modules.bat.enable {
        environment.systemPackages = [ pkgs.bat ];
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          {
            programs.bat = mkBatCfg pkgs;
          }
          // lib.optionalAttrs (config ? stylix) {
            stylix.targets.bat.enable = false;
          }
        );
      };
    };

  nixconf.modules.homeManager.bat =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.bat.enable = lib.mkEnableOption "Bat";
      config = lib.mkIf config.modules.bat.enable {
        programs.bat = mkBatCfg pkgs;
      };
    };
}
