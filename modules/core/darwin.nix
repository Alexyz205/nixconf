{
  config,
  inputs,
  ...
}:
let
  lib = inputs.nixpkgs.lib;
  features = config.nixconf.modules.darwin;
  baseNames = [
    "system"
    "nix"
    "defaults"
    "security"
    "homebrew"
    "fonts"
  ];

  # Same pattern as the NixOS tiers: import each feature and enable it with
  # mkDefault so the host only declares deltas.
  enableDarwinTier = names: {
    imports = map (name: features.${name}) names;
    config.modules.darwin = lib.genAttrs names (_: {
      enable = lib.mkDefault true;
    });
  };
  # Flake-level overlays. The inner nix-darwin module shadows `config`, so bind
  # the flake config first.
  flakeOverlays = config.nixconf.modules.overlays;
  unfreePredicate = config.nixconf.allowUnfreePredicate;

  # Shared nix-darwin boilerplate: host identity + home-manager wiring that
  # every darwin host repeats. Keeps hosts to their deltas only.
  mkDarwinCommon =
    {
      hostName,
      systemStateVersion,
      homeStateVersion,
      userName,
      homeDirectory,
      hmModules ? [ ],
      hmSettings ? { },
    }:
    {
      lib,
      pkgs,
      ...
    }:
    {
      networking.hostName = hostName;
      system.stateVersion = systemStateVersion;
      system.primaryUser = userName;
      nixpkgs.overlays = flakeOverlays;
      nixpkgs.config.allowUnfreePredicate = unfreePredicate;
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = {
          inherit (inputs) lazyvim;
        };
        users.${userName} = lib.mkMerge [
          {
            imports = hmModules ++ [ inputs.sops-nix.homeManagerModules.sops ];
            home = {
              username = userName;
              homeDirectory = lib.mkForce homeDirectory;
              stateVersion = homeStateVersion;
              enableNixpkgsReleaseCheck = false;
            };
            nix.package = lib.mkForce pkgs.nixVersions.latest;
          }
          hmSettings
        ];
      };
    };
in
{
  config.flake-file.inputs.nix-darwin = {
    url = "github:LnL7/nix-darwin";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  config.nixconf = {
    darwinFeatures = {
      # Everything the macOS hosts share: base system, nix, defaults, security,
      # Homebrew and fonts. Hosts add only their deltas.
      base = [ (enableDarwinTier baseNames) ];
    };
    inherit mkDarwinCommon;
  };
}
