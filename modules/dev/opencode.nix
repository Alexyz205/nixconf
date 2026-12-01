_:
let
  baseConfig = builtins.fromJSON (builtins.readFile ../../config/opencode/opencode.json);

  opencodeHome =
    { pkgs }:
    {
      home.packages = [ pkgs.opencode ];
      home.file.".config/opencode/opencode.json".text = builtins.toJSON baseConfig;
    };
in
{
  nixconf.modules.nixos.opencode =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.opencode = {
        enable = lib.mkEnableOption "OpenCode CLI";
      };
      config = lib.mkIf config.modules.opencode.enable {
        environment.systemPackages = [ pkgs.opencode ];
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          { pkgs, ... }:
          opencodeHome { inherit pkgs; }
        );
      };
    };

  nixconf.modules.homeManager.opencode =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.opencode = {
        enable = lib.mkEnableOption "OpenCode CLI";
      };
      config = lib.mkIf config.modules.opencode.enable (opencodeHome {
        inherit pkgs;
      });
    };
}
