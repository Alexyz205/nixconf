_:
let
  theme = import ../../config/theme;

  # Upstream Catppuccin Macchiato theme XML, so the Blender UI follows the
  # rest of the system without forking the file.
  themeXml =
    pkgs:
    pkgs.writeText "${theme.name}.xml" (
      builtins.readFile (
        pkgs.fetchurl {
          url = "https://raw.githubusercontent.com/Zentropivity/catppuccin-blender/e0e5b1092c8f4760014899e423233eb05648300a/Catppuccin_Macchiato.xml";
          hash = "sha256-xy2BV3M3QUEc2wNQ/aTxJXGaTrSCw4XM68e8dRBIRVA=";
        }
      )
    );

  # Upstream portable build with prebuilt CUDA/OptiX kernels (see
  # config/blender/blender-binary.nix for the why and the trade-offs).
  blenderBinary = import ../../config/blender/blender-binary.nix;

  mkBlender =
    pkgs:
    let
      base = blenderBinary pkgs;
    in
    pkgs.symlinkJoin {
      name = "blender-${base.version}";
      paths = [ base ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram "$out/bin/blender" \
          --suffix LD_LIBRARY_PATH : /run/opengl-driver/lib
      '';
      inherit (base) meta;
    };

  homeCfg =
    {
      pkgs,
      lib,
    }:
    let
      blender = mkBlender pkgs;
      versionDir = lib.versions.majorMinor (blenderBinary pkgs).version;
      # XDG launchers only rescan a data dir when it changes, and the package's
      # own entry sits behind ~/.nix-profile — a symlink that is swapped on every
      # switch — so Activities search can miss it. Copy the entry into the stable
      # XDG dir and pin Exec to the wrapped binary instead of relying on PATH.
      desktopEntry = pkgs.runCommand "blender.desktop" { } ''
        mkdir -p $out/share/applications
        substitute ${blender}/share/applications/blender.desktop \
          $out/share/applications/blender.desktop \
          --replace-fail "Exec=blender " "Exec=${blender}/bin/blender "
      '';
    in
    {
      home.packages = [ blender ];
      home.file = {
        ".config/blender/${versionDir}/scripts/presets/interface_theme/${theme.name}.xml".source =
          themeXml pkgs;
        ".local/share/applications/blender.desktop".source =
          "${desktopEntry}/share/applications/blender.desktop";
      };
      home.activation.blenderPrefs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        marker="$HOME/.config/blender/${versionDir}/nixconf-prefs-v2"
        if [ ! -f "$marker" ] || [ ! -f "$HOME/.config/blender/${versionDir}/config/userpref.blend" ]; then
          if $DRY_RUN_CMD ${blender}/bin/blender --background --factory-startup \
            --python ${../../config/blender/seed.py} >/dev/null 2>&1; then
            $DRY_RUN_CMD mkdir -p "$(dirname "$marker")"
            $DRY_RUN_CMD touch "$marker"
          fi
        fi
      '';
      xdg.mimeApps.defaultApplications."application/x-blender" = "blender.desktop";
    };
in
{
  nixconf.modules.nixos.blender =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.blender = {
        enable = lib.mkEnableOption "Blender (official build, prebuilt Cycles CUDA/OptiX)";
      };
      config = lib.mkIf (config.modules.blender.enable && pkgs.stdenv.hostPlatform.isLinux) {
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          { pkgs, lib, ... }:
          homeCfg { inherit pkgs lib; }
        );
      };
    };

  nixconf.modules.homeManager.blender =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.blender = {
        enable = lib.mkEnableOption "Blender (official build, prebuilt Cycles CUDA/OptiX)";
      };
      config = lib.mkIf (config.modules.blender.enable && pkgs.stdenv.hostPlatform.isLinux) (homeCfg {
        inherit pkgs lib;
      });
    };
}
