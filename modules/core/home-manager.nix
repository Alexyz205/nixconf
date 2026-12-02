{
  inputs,
  config,
  self,
  ...
}:
let
  # Ultra-lean container tooling: only what is needed to develop this repo
  # (Nix + editor + git/tmux). Project-specific LSPs/CI stay out of the global
  # container package set and come from devenv or the editor instead.
  coreModules = with config.nixconf.modules.homeManager; [
    packages
    nix
    shell
    git
    ssh
  ];
  shellModules = with config.nixconf.modules.homeManager; [
    bat
    eza
    zoxide
    starship
    tmux
    yazi
  ];
  devModules = with config.nixconf.modules.homeManager; [
    lazygit
    lazyvim
    devenv
    opencode
  ];
  containerModules = coreModules ++ shellModules ++ devModules;
  # Every other profile keeps the full terminal set, including the GUI-adjacent
  # and convenience tools that the container does not need.
  baseModules =
    containerModules
    ++ (with config.nixconf.modules.homeManager; [
      diskusage
      imv
      lazydocker
      btop
      tv
    ]);
  # Opt-in extras, each gated by its own `enable` option. Every extra follows
  # the same shape: the feature module + the flag that switches it on.
  extras = with config.nixconf.modules.homeManager; {
    bitwarden = [
      bitwarden
      { modules.bitwarden.enable = true; }
    ];
    sops = [
      inputs.sops-nix.homeManagerModules.sops
      sops
      { modules.sops.enable = true; }
    ];
    yubikey = [
      yubikey
      { modules.yubikey.enable = true; }
    ];
    ghostty = [
      ghostty
      { modules.ghostty.enable = true; }
    ];
    containers = [
      containers
      { modules.containers.enable = true; }
    ];
    gitlab = [
      gitlab
      { modules.gitlab.enable = true; }
    ];
    nextcloud = [
      nextcloud
      { modules.nextcloud.enable = true; }
    ];
    chromium = [
      chromium
      { modules.chromium.enable = true; }
    ];
    rdp = [
      rdp
      { modules.rdp.enable = true; }
    ];
    moonlight = [
      moonlight
      { modules.moonlight.enable = true; }
    ];
    claude = [
      claude
      { modules.claude.enable = true; }
    ];
    youtubeMusic = [
      youtubeMusic
      { modules.youtubeMusic.enable = true; }
    ];
    thunderbird = [
      thunderbird
      { modules.thunderbird.enable = true; }
    ];
    photocraft = [
      photocraft
      { modules.photocraft.enable = true; }
    ];
    lightcraft = [
      lightcraft
      { modules.lightcraft.enable = true; }
    ];
    pdfcraft = [
      pdfcraft
      { modules.pdfcraft.enable = true; }
    ];
    filmcraft = [
      filmcraft
      { modules.filmcraft.enable = true; }
    ];
    wordcraft = [
      wordcraft
      { modules.wordcraft.enable = true; }
    ];
    gridcraft = [
      gridcraft
      { modules.gridcraft.enable = true; }
    ];
    cadcraft = [
      cadcraft
      { modules.cadcraft.enable = true; }
    ];
    deckcraft = [
      deckcraft
      { modules.deckcraft.enable = true; }
    ];
    soundcraft = [
      soundcraft
      { modules.soundcraft.enable = true; }
    ];
    blender = [
      blender
      { modules.blender.enable = true; }
    ];
    freecad = [
      freecad
      { modules.freecad.enable = true; }
    ];
  };
  # Full ArtCraft suite (Linux-only flake packages), part of the default
  # desktop set.
  artcraft =
    extras.photocraft
    ++ extras.lightcraft
    ++ extras.pdfcraft
    ++ extras.filmcraft
    ++ extras.wordcraft
    ++ extras.gridcraft
    ++ extras.cadcraft
    ++ extras.deckcraft
    ++ extras.soundcraft;

  # One shared predicate for every profile and host (see nixconf.unfreePackages
  # in modules/core/options.nix), so a new unfree package is allowed in one
  # place instead of drifting between per-host lists.
  allowDefaultUnfree = {
    nixpkgs.config.allowUnfreePredicate = config.nixconf.allowUnfreePredicate;
  };

  # Tier 1 — the default desktop set every interactive Linux profile starts
  # from: dotfiles support (sops/yubikey/ghostty/containers), the common apps
  # (gitlab, youtube-music, chromium, artcraft, vlc) and their unfree hook.
  defaultExtra =
    extras.sops
    ++ extras.yubikey
    ++ extras.ghostty
    ++ extras.containers
    ++ extras.gitlab
    ++ extras.youtubeMusic
    ++ extras.chromium
    ++ extras.rdp
    ++ extras.moonlight
    ++ artcraft
    ++ [
      { modules.packages.desktop = true; }
    ];

  # Tier 2 — personal machines: the default set plus the personal-only apps.
  personalExtra =
    defaultExtra
    ++ extras.bitwarden
    ++ extras.claude
    ++ extras.thunderbird
    ++ extras.nextcloud
    ++ extras.blender
    ++ extras.freecad;

  # macOS can't run the Linux-only packages (artcraft/youtube-music,
  # and the `desktop` group's vlc which has no aarch64-darwin build), so it gets
  # a cross-platform subset of the default set.
  macosExtra =
    extras.sops
    ++ extras.yubikey
    ++ extras.ghostty
    ++ extras.containers
    ++ extras.bitwarden
    ++ [ { modules.packages.desktop = true; } ];

  # Required for standalone home-manager on non-NixOS Linux: wires nix.sh into
  # the shell config so $HOME/.nix-profile/bin lands on PATH in managed shells.
  # Every non-darwin standalone config targets a non-NixOS host (Ubuntu desktop,
  # server, container), so this is auto-derived from the system instead of
  # hand-listed per host — any future Linux profile gets it for free.
  genericLinux = {
    targets.genericLinux.enable = true;
  };

  # Shared home base. The module enable flags live in separate modules so a
  # reduced container module list never references options that were not
  # imported.
  commonModule =
    { username, homeDirectory }:
    {
      pkgs,
      lib,
      ...
    }:
    {
      home = {
        inherit username homeDirectory;
        stateVersion = "26.05";
        # nixpkgs-unstable intentionally runs ahead of the latest
        # home-manager release; the version skew is expected here.
        enableNixpkgsReleaseCheck = false;
      };
      modules.packages = {
        basic = lib.mkDefault true;
        security = lib.mkDefault true;
        devTools = lib.mkDefault true;
      };
      home.packages = [ pkgs.nixfmt ];
      gtk.gtk4.theme = null;
    };

  enableAllModules =
    { pkgs, ... }:
    {
      modules = {
        nix.enable = true;
        shell.enable = true;
        ssh.enable = true;
        git.enable = true;
        bat.enable = true;
        eza.enable = true;
        diskusage.enable = true;
        zoxide.enable = true;
        starship.enable = true;
        tmux.enable = true;
        yazi.enable = true;
        imv.enable = pkgs.stdenv.hostPlatform.isLinux;
        lazygit.enable = true;
        lazydocker.enable = true;
        lazyvim.enable = true;
        btop.enable = true;
        tv.enable = true;
        devenv.enable = true;
        opencode.enable = true;
      };
    };

  enableContainerModules = {
    modules = {
      nix.enable = true;
      shell.enable = true;
      ssh.enable = true;
      git.enable = true;
      bat.enable = true;
      eza.enable = true;
      zoxide.enable = true;
      starship.enable = true;
      tmux.enable = true;
      # yazi is part of the shell set; the container has no display server or
      # udisks daemon, so skip the imv opener and the mount plugin.
      yazi = {
        enable = true;
        imageOpener = false;
        mount = false;
      };
      lazygit.enable = true;
      lazyvim.enable = true;
      devenv.enable = true;
      opencode.enable = true;
    };
  };

  mkHome =
    {
      system,
      username,
      homeDirectory,
      modules ? baseModules,
      enableModules ? enableAllModules,
      extra ? [ ],
      hmProfile ? null,
    }:
    let
      # Point the hm aliases at this profile's own flake key so `hm` switches
      # the right configuration on standalone Linux profiles.
      shellTarget = inputs.nixpkgs.lib.mkIf (hmProfile != null) {
        modules.shell.hmProfile = hmProfile;
      };
      # Any non-darwin target is a non-NixOS Linux host, so genericLinux is
      # always part of the module set (see comment above).
      linuxModules = inputs.nixpkgs.lib.optionals (inputs.nixpkgs.lib.hasSuffix "linux" system) [
        genericLinux
      ];
    in
    inputs.home-manager.lib.homeManagerConfiguration {
      # Apply the flake's overlays (e.g. the fetchgit CA wrapper) so standalone
      # profiles get the same patched fetchers as NixOS hosts.
      pkgs = inputs.nixpkgs.legacyPackages.${system}.extend (
        inputs.nixpkgs.lib.composeManyExtensions config.nixconf.modules.overlays
      );
      extraSpecialArgs = {
        inherit (inputs) lazyvim;
        inherit self;
      };
      modules = [
        (commonModule { inherit username homeDirectory; })
        enableModules
      ]
      ++ modules
      ++ [ allowDefaultUnfree ]
      ++ extra
      ++ linuxModules
      ++ [ shellTarget ];
    };
  # install.sh links ~/repos/personal/nixconf to the mounted workspace, so the
  # profile keeps the stable default NIXCONF path without impure eval.
  containerExtra = [
    {
      modules.packages = {
        basic = true;
        nixTools = true;
        ciSecurity = false;
        nixPackaging = false;
        security = false;
        devTools = false;
        desktop = false;
      };
      # The container has no systemd user agent. Keep the SSH_AUTH_SOCK that
      # DevPod forwards from the host instead of overriding it with the
      # home-manager ssh-agent socket path.
      services.ssh-agent.enable = inputs.nixpkgs.lib.mkForce false;
      # Private keys are not mounted into the container; the forwarded agent
      # supplies them. Drop the host-only identity files and let OpenSSH use
      # the agent's keys.
      programs.ssh.settings."*" = {
        IdentitiesOnly = inputs.nixpkgs.lib.mkForce "no";
        IdentityFile = inputs.nixpkgs.lib.mkForce [ ];
      };
    }
  ];
in
{
  flake-file.inputs.home-manager = {
    url = "github:nix-community/home-manager";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # Public API for downstream flakes that build their own profiles from these
  # home-manager modules and the shared extra tiers.
  nixconf.homeManagerApi = {
    inherit
      baseModules
      extras
      defaultExtra
      mkHome
      ;
    homeManagerModules = config.nixconf.modules.homeManager;
  };

  flake.homeConfigurations = {
    "alexis@macos" = mkHome {
      system = "aarch64-darwin";
      username = "alexis";
      homeDirectory = "/Users/alexis";
      hmProfile = "alexis@macos";
      extra = macosExtra;
    };
    "alexis@linux" = mkHome {
      system = "x86_64-linux";
      username = "alexis";
      homeDirectory = "/home/alexis";
      hmProfile = "alexis@linux";
      extra = personalExtra;
    };
    # Headless Ubuntu server: terminal-only, no GUI extras.
    "alexis@server" = mkHome {
      system = "x86_64-linux";
      username = "alexis";
      homeDirectory = "/home/alexis";
      hmProfile = "alexis@server";
      extra = extras.sops ++ extras.bitwarden;
    };
    # DevPod/devcontainer profile. The Dockerfile creates alexis before DevPod
    # runs the dotfiles script, and DevPod maps its UID/GID to the host.
    "alexis@container" = mkHome {
      system = "x86_64-linux";
      username = "alexis";
      homeDirectory = "/home/alexis";
      hmProfile = "alexis@container";
      modules = containerModules;
      enableModules = enableContainerModules;
      extra = containerExtra;
    };
  };
}
