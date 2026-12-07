_:
let
  palette = import ../../config/theme;
  lazygitAliases = {
    lg = "lazygit";
  };
  homeCfg = {
    programs.lazygit = lazygitCfg;
    programs.zsh.shellAliases = lazygitAliases;
  };
  lazygitCfg = {
    enable = true;
    settings = {
      gui.theme = {
        activeBorderColor = [
          "${palette.peach}"
          "bold"
        ];
        inactiveBorderColor = [ "${palette.overlay1}" ];
        searchingActiveBorderColor = [ "${palette.pink}" ];
        optionsTextColor = [ "${palette.sapphire}" ];
        selectedLineBgColor = [ "${palette.surface0}" ];
        inactiveViewSelectedLineBgColor = [ "${palette.surface1}" ];
        cherryPickedCommitFgColor = [ "${palette.green}" ];
        cherryPickedCommitBgColor = [ "${palette.surface1}" ];
        markedBaseCommitFgColor = [ "${palette.sapphire}" ];
        markedBaseCommitBgColor = [ "${palette.surface1}" ];
        unstagedChangesColor = [ "${palette.red}" ];
        defaultFgColor = [ "${palette.text}" ];
        # Moved under gui.theme in lazygit 0.66 (was gui.authorColors).
        authorColors = {
          "*" = "${palette.lavender}";
          Alexyz205 = "${palette.sapphire}";
          "Alexis Pigeon" = "${palette.sapphire}";
        };
      };
      git.diffRenderers = [
        {
          colorArg = "always";
          command = "delta --paging=never";
        }
      ];
      services."gitlab.alexyz.org" = "gitlab:gitlab.alexyz.org";
    };
  };
in
{
  nixconf.modules.nixos.lazygit =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.lazygit.enable = lib.mkEnableOption "Lazygit";
      config = lib.mkIf config.modules.lazygit.enable {
        environment.systemPackages = [ pkgs.lazygit ];
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          homeCfg
          // lib.optionalAttrs (config ? stylix) {
            # We ship our own theme; stylix's lazygit target would
            # concat its gui.theme color lists onto ours (home-manager list
            # merge), producing doubled/duplicated colors. Same guard as
            # yazi/starship/bat.
            stylix.targets.lazygit.enable = false;
          }
        );
      };
    };

  nixconf.modules.homeManager.lazygit =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.lazygit.enable = lib.mkEnableOption "Lazygit";
      config = lib.mkIf config.modules.lazygit.enable (
        homeCfg
        // {
          home.packages = [ pkgs.lazygit ];
        }
      );
    };
}
