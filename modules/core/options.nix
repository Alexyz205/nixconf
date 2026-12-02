{ inputs, config, ... }:
let
  lib = inputs.nixpkgs.lib;
in
{
  config = {
    systems = [
      "x86_64-linux"
      "aarch64-darwin"
    ];

    # Apply the flake's overlays (fetchgit CA wrapper, package fixes) to the
    # perSystem pkgs used by custom packages (niri, noctalia, ...) too,
    # not just the NixOS / home-manager pkgs. flake-parts' default perSystem
    # pkgs is mkOptionDefault'd, so a plain assignment wins.
    perSystem =
      {
        system,
        ...
      }:
      {
        _module.args.pkgs = inputs.nixpkgs.legacyPackages.${system}.extend (
          lib.composeManyExtensions config.nixconf.modules.overlays
        );
      };
  };

  options.nixconf = {
    modules = {
      nixos = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
      };
      homeManager = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
      };
      darwin = lib.mkOption {
        type = lib.types.lazyAttrsOf lib.types.raw;
        default = { };
      };
      overlays = lib.mkOption {
        type = lib.types.listOf lib.types.raw;
        default = [ ];
      };
    };

    # Single source of truth for unfree packages. Both the NixOS hosts and the
    # standalone home-manager profiles use `nixconf.allowUnfreePredicate`, so a
    # new unfree package is allowed everywhere at once instead of drifting
    # between per-host allowUnfreePredicate lists.
    unfreePackages = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "claude-desktop"
        "steam"
        "steam-unwrapped"
        "vesktop"
        "nvidia-x11"
        "nvidia-settings"
      ];
      description = "Package names allowed through nixpkgs' unfree check on every host and profile.";
    };
    allowUnfreePredicate = lib.mkOption {
      type = lib.types.raw;
      default =
        pkg:
        builtins.elem (lib.getName pkg) config.nixconf.unfreePackages
        || builtins.any (license: license == lib.licenses.nvidiaCudaRedist) (
          lib.lists.toList (pkg.meta.license or [ ])
        );
      description = "Predicate installed as nixpkgs.config.allowUnfreePredicate.";
    };

    # Private namespace for internal helpers. Kept OFF `config.flake.*` so
    # flake-parts does not expose them as top-level flake outputs (which makes
    # `nix flake check` warn about unknown outputs).
    nixosFeatures = lib.mkOption {
      type = lib.types.lazyAttrsOf (lib.types.listOf lib.types.raw);
      default = { };
    };
    # Every feature name referenced by a NixOS tier, for the eval-time check
    # that catches typos before a host build does.
    nixosTierNames = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
    # ArtCraft app names exported by modules/creative/artcraft.nix, so the
    # NixOS tier and the home-manager extras derive from one registry.
    artcraftNames = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
    };
    # Public software key generated on the workstation. It is authorized on the
    # NAS/ISO hosts that need to accept that machine, so one literal lives here
    # instead of being copied into every host file.
    workstationSshKey = lib.mkOption {
      type = lib.types.str;
      default = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOBMQLDh11pxkVlW041VH9OmAYhpSwVwFu7vbOezQrIU alexis@workstation";
      description = "Public SSH key of the workstation software identity.";
    };
    darwinFeatures = lib.mkOption {
      type = lib.types.lazyAttrsOf (lib.types.listOf lib.types.raw);
      default = { };
    };
    mkHostCommon = lib.mkOption { type = lib.types.raw; };
    homeManagerApi = lib.mkOption {
      type = lib.types.raw;
      default = { };
      description = "Home-manager helpers exported to downstream flakes.";
    };
    mkDarwinCommon = lib.mkOption { type = lib.types.raw; };
    mkBtrfsLayout = lib.mkOption { type = lib.types.raw; };
  };
}
