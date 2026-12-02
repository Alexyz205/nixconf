{
  config,
  inputs,
  ...
}:
let
  lib = inputs.nixpkgs.lib;
  features = config.nixconf.modules.nixos;

  # Terminal-only tooling: the default for every NixOS host with home-manager.
  baseNames = [
    "nix"
    "users"
    "security"
    "ssh"
    "shell"
    "git"
    "bitwarden"
    "packages"
    "starship"
    "tmux"
    "bat"
    "eza"
    "diskusage"
    "zoxide"
    "lazygit"
    "lazydocker"
    "lazyvim"
    "yazi"
    "tv"
    "opencode"
  ];
  # Full headless server: base + storage, secrets and the container runtime.
  serverNames = baseNames ++ [
    "boot"
    "disko"
    "sops"
    "nextcloud"
    "podman"
    "containers"
    "backup"
    "monitoring"
    "secureBoot"
    "wakeOnLan"
    "impermanence"
  ];
  # Interactive desktop host on top of the server stack.
  desktopNames =
    serverNames
    ++ [
      "network"
      "yubikey"
      "devenv"
      "btop"
      "ghostty"
      "niri"
      "wallpaper"
      "noctalia"
      "hiddenApps"
      "lock"
      "chromium"
      "gitlab"
      "claude"
      "discord"
      "steam"
      "heroic"
      "prism"
      "controller"
      "thunderbird"
      "youtubeMusic"
      "blender"
      "freecad"
      "imv"
      "rdp"
      "moonlight"
    ]
    ++ config.nixconf.artcraftNames;

  # Features that are imported by a tier but stay off until a host opts in
  # (they change boot security or need an external backup destination).
  optInNames = [
    "backup"
    "secureBoot"
    "impermanence"
  ];

  # A tier is a single NixOS module that both imports the feature modules and
  # switches them on with `mkDefault`. Hosts then declare only their deltas and
  # can still disable any feature with a plain `modules.<name>.enable = false`.
  enableTier = names: {
    imports = map (name: features.${name}) names;
    config.modules = lib.genAttrs (builtins.filter (name: !builtins.elem name optInNames) names) (_: {
      enable = lib.mkDefault true;
    });
  };

  # Shared NixOS host boilerplate: system defaults + home-manager wiring that
  # every disko-managed host repeats. Keeps hosts to their deltas only.
  mkHostCommon =
    {
      hostName,
      stateVersion,
    }:
    let
      sshClient = config.nixconf.modules.homeManager.ssh;
      # Flake-level overlays (e.g. the fetchgit CA wrapper). The inner NixOS
      # module shadows `config`, so bind the flake config first.
      flakeOverlays = config.nixconf.modules.overlays;
      unfreePredicate = config.nixconf.allowUnfreePredicate;
    in
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      system.stateVersion = stateVersion;
      networking.hostName = hostName;
      nixpkgs.overlays = flakeOverlays;
      # One unfree predicate for every host (see nixconf.allowUnfreePredicate).
      nixpkgs.config.allowUnfreePredicate = unfreePredicate;
      # Latest stable Nix for the daemon + CLI on every host.
      nix.package = pkgs.nixVersions.latest;
      time.timeZone = "Europe/Paris";
      i18n.defaultLocale = "en_US.UTF-8";
      hardware.enableRedistributableFirmware = true;
      home-manager = {
        useGlobalPkgs = true;
        extraSpecialArgs = {
          inherit (inputs) lazyvim;
        };
        # Base SSH client config for every home-manager NixOS host.
        sharedModules = [ sshClient ];
        # Every interactive account gets the same skeleton: state version, the
        # latest Nix, and the SSH client module. Hosts with more than one
        # account opt in through modules.users.homeUsers.
        users = lib.genAttrs config.modules.users.homeUsers (_: {
          home.stateVersion = lib.mkDefault stateVersion;
          home.enableNixpkgsReleaseCheck = false;
          nix.package = lib.mkForce pkgs.nixVersions.latest;
          modules.ssh.enable = lib.mkDefault true;
        });
      };
    };
in
{
  config.nixconf = {
    nixosFeatures = {
      base = [ (enableTier baseNames) ];
      server = [ (enableTier serverNames) ];
      desktop = [ (enableTier desktopNames) ];
    };
    nixosTierNames = lib.unique (baseNames ++ serverNames ++ desktopNames);
    inherit mkHostCommon;
  };

  # Public API for downstream flakes (e.g. a private work configuration) that
  # build hosts on top of these feature modules without vendoring them.
  config.flake.lib = {
    inherit (config.nixconf) mkHostCommon nixosFeatures;
    nixosModules = config.nixconf.modules.nixos;
    homeManager = config.nixconf.homeManagerApi;
  };
}
