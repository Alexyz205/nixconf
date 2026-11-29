_:
let
  palette = import ../../config/theme;

  lazyDockerCfg = {
    enable = true;
    settings = {
      gui = {
        border = "rounded";
        theme = {
          activeBorderColor = [
            "${palette.peach}"
            "bold"
          ];
          inactiveBorderColor = [ "${palette.overlay1}" ];
          selectedLineBgColor = [ "${palette.surface0}" ];
          optionsTextColor = [ "${palette.sapphire}" ];
        };
      };
    };
  };
in
{
  nixconf.modules.nixos.lazydocker =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.lazydocker.enable = lib.mkEnableOption "Lazydocker (Docker TUI)";
      config = lib.mkIf config.modules.lazydocker.enable {
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (_: {
          programs.lazydocker = lazyDockerCfg;
        });
      };
    };

  nixconf.modules.homeManager.lazydocker =
    {
      config,
      lib,
      ...
    }:
    {
      options.modules.lazydocker.enable = lib.mkEnableOption "Lazydocker (Docker TUI)";
      config = lib.mkIf config.modules.lazydocker.enable {
        programs.lazydocker = lazyDockerCfg;
      };
    };
}
