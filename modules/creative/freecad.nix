{ lib, ... }:
let
  catppuccinSrc =
    pkgs:
    pkgs.fetchFromGitHub {
      owner = "cnvuls";
      repo = "CatppuccinTheme";
      rev = "67157dc98fba2ec841162ece6db32cde169bacab";
      hash = "sha256-OhAZVGKSFshAZ8f/10Sb/Y5+rJecnas2szH8ujSdgOY=";
    };

  mkFreecad =
    pkgs:
    pkgs.freecad.customize {
      name = "freecad";
      makeWrapperFlags = [
        "--set"
        "QT_QPA_PLATFORM"
        "xcb"
        # FreeCAD 1.1 looks its home up with getpwuid() and throws (then
        # segfaults on the uninitialised interpreter) when the host resolves
        # users through a service the Nix glibc can't load — e.g. SSSD/LDAP
        # accounts that aren't in /etc/passwd, as on the work stations.
        # Pointing the custom dirs at the standard XDG locations skips the
        # lookup and keeps the on-disk layout unchanged.
        "--run"
        "export FREECAD_USER_HOME=\"$HOME/.config/FreeCAD/${versionDir pkgs}\" FREECAD_USER_DATA=\"$HOME/.local/share/FreeCAD/${versionDir pkgs}\"; mkdir -p \"$FREECAD_USER_HOME\" \"$FREECAD_USER_DATA\""
      ];
    };

  versionDir =
    pkgs: "v${lib.replaceStrings [ "." ] [ "-" ] (lib.versions.majorMinor pkgs.freecad.version)}";

  homeCfg =
    { pkgs, lib }:
    let
      freecad = mkFreecad pkgs;
      activeTheme = import ../../config/theme;
      recolor = activeTheme.mkRecolor pkgs;
      upstreamTheme = catppuccinSrc pkgs;
      # Recolor the text assets (QSS, preference packs, SVG icons) in place;
      # upstream filenames keep theme.py and the preference pack valid.
      catppuccin = pkgs.runCommand "${activeTheme.slug}-freecad-theme" { } ''
        mkdir -p $out
        cp -r ${upstreamTheme}/CatppuccinNights $out/
        cp -r ${upstreamTheme}/CatppuccinPreferences $out/
        chmod -R u+w $out
        find $out -type f \( -name '*.qss' -o -name '*.cfg' -o -name '*.svg' \) \
          -exec sed -i ${recolor.sedArgs} {} +
      '';
      dir = versionDir pkgs;
      # XDG launchers only rescan a data dir when it changes, and the package's
      # own entry sits behind ~/.nix-profile — a symlink that is swapped on every
      # switch — so Activities search can miss it. Copy the entry into the stable
      # XDG dir and pin Exec to the wrapped binary instead of relying on PATH.
      desktopEntry = pkgs.runCommand "org.freecad.FreeCAD.desktop" { } ''
        mkdir -p $out/share/applications
        substitute ${freecad}/share/applications/org.freecad.FreeCAD.desktop \
          $out/share/applications/org.freecad.FreeCAD.desktop \
          --replace-fail "Exec=FreeCAD " "Exec=${freecad}/bin/freecad "
      '';
    in
    {
      home.packages = [ freecad ];
      home.file = {
        ".local/share/applications/org.freecad.FreeCAD.desktop".source =
          "${desktopEntry}/share/applications/org.freecad.FreeCAD.desktop";
        ".local/share/FreeCAD/${dir}/Gui/Stylesheets/CatppuccinNights.qss".source =
          "${catppuccin}/CatppuccinNights/CatppuccinNights.qss";
        ".local/share/FreeCAD/${dir}/Gui/Stylesheets/images_dark-light".source =
          "${catppuccin}/CatppuccinNights/images_dark-light";
        ".local/share/FreeCAD/${dir}/Gui/Stylesheets/overlay".source =
          "${catppuccin}/CatppuccinNights/overlay";
      };
      home.activation.freecadPrefs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        cfgdir="$HOME/.config/FreeCAD/${dir}"
        marker="$cfgdir/nixconf-prefs-v2"
        # Reset the config to the Catppuccin preference pack plus the nixconf
        # best-practice preset once per preset version. Later GUI changes stick
        # until the marker version is bumped.
        if [ ! -f "$cfgdir/user.cfg" ] || [ ! -f "$cfgdir/system.cfg" ] || [ ! -f "$marker" ]; then
          mkdir -p "$cfgdir"
          cp --no-preserve=mode,ownership "${catppuccin}/CatppuccinNights/CatppuccinNights.cfg" "$cfgdir/system.cfg"
          cp --no-preserve=mode,ownership "${catppuccin}/CatppuccinPreferences/CatppuccinPreferences.cfg" "$cfgdir/user.cfg"
          if $DRY_RUN_CMD ${freecad}/bin/freecadcmd -c "exec(open('${../../config/freecad/seed.py}').read())" >/dev/null 2>&1; then
            $DRY_RUN_CMD touch "$marker"
          fi
        fi
        # FreeCAD only exposes preference packs through the GUI, so the theme is
        # selected here instead. Re-applied whenever user.cfg no longer points at
        # the Catppuccin style sheet / overlay (first switch, or a manual change).
        if ! grep -qsF "Name=\"StyleSheet\">CatppuccinNights.qss" "$cfgdir/user.cfg" ||
          ! grep -qsF "Name=\"OverlayActiveStyleSheet\">CatppuccinNights_Overlay.qss" "$cfgdir/user.cfg"; then
          $DRY_RUN_CMD ${freecad}/bin/freecadcmd -c "exec(open('${../../config/freecad/theme.py}').read())" >/dev/null 2>&1 || true
        fi
      '';
      xdg.mimeApps.defaultApplications."application/x-extension-fcstd" = "org.freecad.FreeCAD.desktop";
    };
in
{
  nixconf.modules.nixos.freecad =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.freecad.enable = lib.mkEnableOption "FreeCAD";
      config = lib.mkIf (config.modules.freecad.enable && pkgs.stdenv.hostPlatform.isLinux) {
        home-manager.users = lib.genAttrs config.modules.users.homeUsers (
          _:
          { pkgs, lib, ... }:
          homeCfg { inherit pkgs lib; }
        );
      };
    };

  nixconf.modules.homeManager.freecad =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.freecad.enable = lib.mkEnableOption "FreeCAD";
      config = lib.mkIf (config.modules.freecad.enable && pkgs.stdenv.hostPlatform.isLinux) (homeCfg {
        inherit pkgs lib;
      });
    };
}
