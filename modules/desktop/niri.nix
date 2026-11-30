{
  inputs,
  ...
}:
let
  palette = import ../../config/theme;

  # Build the wrapped niri. The base settings below are host-agnostic; hosts
  # layer hardware-specific bits (outputs, GPU debug) through the
  # `modules.niri.settings` option instead of baking them into this shared
  # feature module.
  mkNiri =
    {
      pkgs,
      settings ? { },
      wallpaper ? null,
    }:
    let
      # Interpolate the fallback instead of `toString`: toString drops the store
      # reference, so a garbage collection can delete the wallpaper the swaybg
      # argv still points at.
      wallpaperPath =
        if wallpaper != null then wallpaper else "${palette.wallpapers.${palette.defaultWallpaper}}";

      # workspace "name" {} in declaration order (extraSettings preserves order,
      # unlike the `workspaces` option which sorts alphabetically).
      namedWorkspace = name: _: {
        props = name;
        content = { };
      };

      # bind with a hotkey-overlay-title so it shows up in niri's cheat sheet.
      hotkey = desc: content: _: {
        props."hotkey-overlay-title" = desc;
        inherit content;
      };
      # workspace focus bind with a cheat-sheet entry.
      ws = name: hotkey "Workspace: ${name}" { focus-workspace = name; };

      baseSettings = {
        prefer-no-csd = _: { };
        debug.honor-xdg-activation-with-invalid-serial = _: { };

        input = {
          keyboard = {
            xkb.layout = "us";
            xkb.options = "caps:escape";
            repeat-rate = 40;
            repeat-delay = 250;
          };
          touchpad = {
            natural-scroll = _: { };
            tap = _: { };
          };
          mouse.accel-profile = "flat";
        };

        # Only binds that differ from niri's defaults get a hotkey-overlay-title;
        # the rest are stock keys that niri's built-in cheat sheet (Mod+Shift+/)
        # already shows. niri does NOT auto-apply default binds, so they must be
        # declared here.
        binds = {
          # Cheat sheet.
          "Mod+Shift+Slash".show-hotkey-overlay = _: { };

          # Launch.
          "Mod+T" = hotkey "Open a Terminal" { spawn = pkgs.lib.getExe pkgs.ghostty; };
          "Mod+Return" = hotkey "Open a Terminal" { spawn = pkgs.lib.getExe pkgs.ghostty; };
          "Mod+D" = hotkey "Run an Application" {
            spawn-sh = "${pkgs.lib.getExe pkgs.noctalia} msg panel-toggle launcher";
          };
          "Mod+S" = hotkey "Open Browser" { spawn-sh = pkgs.lib.getExe pkgs.chromium; };
          "Mod+Ctrl+V" = hotkey "Clipboard history" {
            spawn-sh = "${pkgs.lib.getExe pkgs.noctalia} msg panel-toggle clipboard";
          };

          # Windows.
          "Mod+Q" = _: {
            props.repeat = false;
            content.close-window = _: { };
          };
          "Mod+O" = _: {
            props.repeat = false;
            content.toggle-overview = _: { };
          };

          "Mod+Left".focus-column-left = _: { };
          "Mod+Down".focus-window-down = _: { };
          "Mod+Up".focus-window-up = _: { };
          "Mod+Right".focus-column-right = _: { };
          "Mod+H".focus-column-left = _: { };
          "Mod+J".focus-window-down = _: { };
          "Mod+K".focus-window-up = _: { };
          "Mod+L".focus-column-right = _: { };

          "Mod+Ctrl+Left".move-column-left = _: { };
          "Mod+Ctrl+Down".move-window-down = _: { };
          "Mod+Ctrl+Up".move-window-up = _: { };
          "Mod+Ctrl+Right".move-column-right = _: { };
          "Mod+Ctrl+H".move-column-left = _: { };
          "Mod+Ctrl+J".move-window-down = _: { };
          "Mod+Ctrl+K".move-window-up = _: { };
          "Mod+Ctrl+L".move-column-right = _: { };

          "Mod+Home".focus-column-first = _: { };
          "Mod+End".focus-column-last = _: { };
          "Mod+Ctrl+Home".move-column-to-first = _: { };
          "Mod+Ctrl+End".move-column-to-last = _: { };

          "Mod+Shift+Left".focus-monitor-left = _: { };
          "Mod+Shift+Down".focus-monitor-down = _: { };
          "Mod+Shift+Up".focus-monitor-up = _: { };
          "Mod+Shift+Right".focus-monitor-right = _: { };
          "Mod+Shift+H".focus-monitor-left = _: { };
          "Mod+Shift+J".focus-monitor-down = _: { };
          "Mod+Shift+K".focus-monitor-up = _: { };
          "Mod+Shift+L".focus-monitor-right = _: { };

          "Mod+Shift+Ctrl+Left".move-column-to-monitor-left = _: { };
          "Mod+Shift+Ctrl+Down".move-column-to-monitor-down = _: { };
          "Mod+Shift+Ctrl+Up".move-column-to-monitor-up = _: { };
          "Mod+Shift+Ctrl+Right".move-column-to-monitor-right = _: { };
          "Mod+Shift+Ctrl+H".move-column-to-monitor-left = _: { };
          "Mod+Shift+Ctrl+J".move-column-to-monitor-down = _: { };
          "Mod+Shift+Ctrl+K".move-column-to-monitor-up = _: { };
          "Mod+Shift+Ctrl+L".move-column-to-monitor-right = _: { };

          "Mod+Page_Down".focus-workspace-down = _: { };
          "Mod+Page_Up".focus-workspace-up = _: { };
          "Mod+U".focus-workspace-down = _: { };
          "Mod+I".focus-workspace-up = _: { };

          "Mod+Ctrl+Page_Down".move-column-to-workspace-down = _: { };
          "Mod+Ctrl+Page_Up".move-column-to-workspace-up = _: { };
          "Mod+Ctrl+U".move-column-to-workspace-down = _: { };
          "Mod+Ctrl+I".move-column-to-workspace-up = _: { };

          "Mod+Shift+Page_Down".move-workspace-down = _: { };
          "Mod+Shift+Page_Up".move-workspace-up = _: { };
          "Mod+Shift+U".move-workspace-down = _: { };
          "Mod+Shift+I".move-workspace-up = _: { };

          # Column/workspace layout.
          "Mod+BracketLeft".consume-or-expel-window-left = _: { };
          "Mod+BracketRight".consume-or-expel-window-right = _: { };
          "Mod+Comma".consume-window-into-column = _: { };
          "Mod+Period".expel-window-from-column = _: { };

          "Mod+R".switch-preset-column-width = _: { };
          "Mod+Shift+R".switch-preset-column-width-back = _: { };
          "Mod+Ctrl+Shift+R".switch-preset-window-height = _: { };
          "Mod+Ctrl+R".reset-window-height = _: { };

          "Mod+F".maximize-column = _: { };
          "Mod+Shift+F".fullscreen-window = _: { };
          "Mod+M".maximize-window-to-edges = _: { };
          "Mod+Ctrl+F".expand-column-to-available-width = _: { };
          "Mod+C".center-column = _: { };
          "Mod+Ctrl+C".center-visible-columns = _: { };

          "Mod+Minus".set-column-width = "-10%";
          "Mod+Equal".set-column-width = "+10%";
          "Mod+Shift+Minus".set-window-height = "-10%";
          "Mod+Shift+Equal".set-window-height = "+10%";

          "Mod+V".toggle-window-floating = _: { };
          "Mod+Shift+V".switch-focus-between-floating-and-tiling = _: { };
          "Mod+W".toggle-column-tabbed-display = _: { };

          # Workspaces (digit binds, named so Mod+1 is always "dev").
          "Mod+1" = ws "dev";
          "Mod+2" = ws "main";
          "Mod+3" = ws "game";
          "Mod+4" = ws "4";
          "Mod+5" = ws "5";
          "Mod+6" = ws "6";
          "Mod+7" = ws "7";
          "Mod+8" = ws "8";
          "Mod+9" = ws "9";
          "Mod+0" = ws "10";

          "Mod+Shift+1".move-column-to-workspace = "dev";
          "Mod+Shift+2".move-column-to-workspace = "main";
          "Mod+Shift+3".move-column-to-workspace = "game";
          "Mod+Shift+4".move-column-to-workspace = "4";
          "Mod+Shift+5".move-column-to-workspace = "5";
          "Mod+Shift+6".move-column-to-workspace = "6";
          "Mod+Shift+7".move-column-to-workspace = "7";
          "Mod+Shift+8".move-column-to-workspace = "8";
          "Mod+Shift+9".move-column-to-workspace = "9";
          "Mod+Shift+0".move-column-to-workspace = "10";

          # Wheel.
          "Mod+WheelScrollDown" = _: {
            props."cooldown-ms" = 150;
            content.focus-workspace-down = _: { };
          };
          "Mod+WheelScrollUp" = _: {
            props."cooldown-ms" = 150;
            content.focus-workspace-up = _: { };
          };
          "Mod+Ctrl+WheelScrollDown" = _: {
            props."cooldown-ms" = 150;
            content.move-column-to-workspace-down = _: { };
          };
          "Mod+Ctrl+WheelScrollUp" = _: {
            props."cooldown-ms" = 150;
            content.move-column-to-workspace-up = _: { };
          };

          "Mod+WheelScrollRight".focus-column-right = _: { };
          "Mod+WheelScrollLeft".focus-column-left = _: { };
          "Mod+Ctrl+WheelScrollRight".move-column-right = _: { };
          "Mod+Ctrl+WheelScrollLeft".move-column-left = _: { };

          "Mod+Shift+WheelScrollDown".focus-column-right = _: { };
          "Mod+Shift+WheelScrollUp".focus-column-left = _: { };
          "Mod+Ctrl+Shift+WheelScrollDown".move-column-right = _: { };
          "Mod+Ctrl+Shift+WheelScrollUp".move-column-left = _: { };

          # Screenshots.
          "Print".screenshot = _: { };
          "Ctrl+Print".screenshot-screen = _: { };
          "Alt+Print".screenshot-window = _: { };

          # System.
          "Mod+Escape" = _: {
            props."allow-inhibiting" = false;
            content.toggle-keyboard-shortcuts-inhibit = _: { };
          };
          "Mod+Shift+E" = hotkey "Exit niri" { quit = _: { }; };
          "Mod+Shift+Q" = _: { content.quit = _: { }; };
          "Mod+Shift+P" = hotkey "Power off monitors" { power-off-monitors = _: { }; };
          # Lock via logind: `loginctl lock-session` fires swayidle's `lock`
          # event (modules/desktop/lock.nix), the same code path as the idle
          # lock. There is no `systemctl lock` verb.
          "Mod+X" = hotkey "Lock screen" {
            spawn-sh = "${pkgs.lib.getExe' pkgs.systemd "loginctl"} lock-session";
          };
          # Short break: keep the LUKS key in RAM (fast resume, no unlock).
          "Mod+Ctrl+X" = hotkey "Suspend" {
            spawn-sh = "${pkgs.lib.getExe' pkgs.systemd "systemctl"} suspend";
          };

          # Volume.
          "XF86AudioRaiseVolume" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%+";
          };
          "XF86AudioLowerVolume" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "wpctl set-volume -l 1.4 @DEFAULT_AUDIO_SINK@ 5%-";
          };
          "XF86AudioMute" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          };

          # Transport. niri maps none of these by default, so both the keyboard
          # media keys and the AVRCP buttons of a Bluetooth headset are dropped
          # without an explicit bind (playerctl drives the active MPRIS player).
          "XF86AudioPlay" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${pkgs.lib.getExe pkgs.playerctl} play-pause";
          };
          "XF86AudioPause" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${pkgs.lib.getExe pkgs.playerctl} play-pause";
          };
          "XF86AudioStop" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${pkgs.lib.getExe pkgs.playerctl} stop";
          };
          "XF86AudioPrev" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${pkgs.lib.getExe pkgs.playerctl} previous";
          };
          "XF86AudioNext" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${pkgs.lib.getExe pkgs.playerctl} next";
          };
        };

        layout = {
          gaps = 5;
          always-center-single-column = _: { };
          background-color = "transparent";
          focus-ring = {
            width = 2;
            active-color = palette.mauve;
            inactive-color = palette.surface0;
          };
        };
        cursor.xcursor-size = 24;
        layer-rules = [
          {
            matches = [ { namespace = "^swaybg$"; } ];
            place-within-backdrop = true;
          }
        ];
        window-rules = [
          {
            matches = [ { app-id = "^(chromium|chromium-browser|Chromium)$"; } ];
            open-on-workspace = "main";
          }
          {
            matches = [ { app-id = "^com\\.mitchellh\\.ghostty$"; } ];
            open-on-workspace = "dev";
          }
          {
            # Steam client itself (windowed; only the games go fullscreen).
            matches = [ { app-id = "^steam$"; } ];
            open-on-workspace = "game";
          }
          {
            # Steam games (native and Proton windows report as steam_app_<id>).
            # Open fullscreen so they fill the ultrawide output and the cursor
            # is confined, matching how gamescope-launched titles behave.
            matches = [ { app-id = "^steam_app_[0-9]+$"; } ];
            open-on-workspace = "game";
            open-fullscreen = true;
          }
          {
            # Games launched through gamescope present as a single native
            # Wayland window (app-id "gamescope"). Go fullscreen so the
            # cursor is confined and the 16:9 letterbox fills the ultrawide.
            matches = [ { app-id = "^gamescope$"; } ];
            open-on-workspace = "game";
            open-fullscreen = true;
          }
          {
            matches = [ { app-id = "^vesktop$"; } ];
            open-on-workspace = "game";
          }
          {
            # RDP fallback for remote Windows desktops (Remmina, or a bare
            # FreeRDP client).
            # Remmina reports "remmina" on Wayland and org.remmina.Remmina from
            # its desktop file; xfreerdp/sdl-freerdp arrive through XWayland.
            matches = [
              { app-id = "^(remmina|org\\.remmina\\.Remmina)$"; }
              { app-id = "^(xfreerdp|wlfreerdp|sdl-freerdp|freerdp|FreeRDP)$"; }
            ];
            open-on-workspace = "game";
          }
          {
            # Moonlight: both the browser and the streaming window use the
            # upstream desktop-file app-id, so streams stay on workspace 3.
            # Niri refuses SDL/Wayland exclusive fullscreen, so force the
            # compositor fullscreen state here instead of relying on the client.
            matches = [ { app-id = "^com\\.moonlight_stream\\.Moonlight$"; } ];
            open-on-workspace = "game";
            open-fullscreen = true;
          }
          {
            matches = [ { } ];
            geometry-corner-radius = 20.0;
            clip-to-geometry = true;
          }
          # Dofus 3 (Unity, X11 window via xwayland-satellite): maximise to the
          # edges instead of going fullscreen. niri hides floating windows over
          # a fullscreen one, which would hide the Ganymède guide overlay. The
          # game draws its own frame, so undo the catch-all rounding above.
          {
            matches = [
              { app-id = "^[Dd]ofus$"; }
              { title = "^Dofus"; }
            ];
            open-maximized-to-edges = true;
            open-fullscreen = false;
            open-floating = false;
            geometry-corner-radius = 0.0;
            clip-to-geometry = false;
          }
          # Ganymède guide overlay: floating keeps it above the tiled game (the
          # app's own alwaysOnTop hint is a no-op on Wayland), opened unfocused
          # so it does not steal the keyboard from Dofus, pinned to the
          # top-right corner. Its window is transparent and self-rounded, so
          # skip the catch-all radius/clip.
          {
            matches = [
              { app-id = "^[Gg]anymede$"; }
              { app-id = "^com\\.ganymede"; }
              { title = "^Ganym"; }
            ];
            open-floating = true;
            open-focused = false;
            default-floating-position = _: {
              props = {
                x = 0;
                y = 0;
                relative-to = "top-right";
              };
            };
            geometry-corner-radius = 0.0;
            clip-to-geometry = false;
          }
        ];

        xwayland-satellite.path = pkgs.lib.getExe pkgs.xwayland-satellite;
        spawn-at-startup = [
          (pkgs.lib.getExe pkgs.noctalia)
          [
            (pkgs.lib.getExe pkgs.swaybg)
            "-i"
            wallpaperPath
            "-m"
            "fill"
          ]
        ];
      };
    in
    inputs.wrapper-modules.wrappers.niri.wrap {
      inherit pkgs;
      settings = pkgs.lib.recursiveUpdate baseSettings settings;
      extraSettings = [
        { workspace = namedWorkspace "dev"; }
        { workspace = namedWorkspace "main"; }
        { workspace = namedWorkspace "game"; }
      ];
    };
in
{
  flake-file.inputs.wrapper-modules = {
    url = "github:BirdeeHub/nix-wrapper-modules";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    if system == "x86_64-linux" then
      {
        # Default (host-agnostic) build, e.g. `nix build .#niri`.
        packages.niri = mkNiri {
          inherit pkgs;
        };
      }
    else
      { };

  nixconf.modules.nixos.niri =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.niri = {
        enable = lib.mkEnableOption "Niri scrollable-tiling WM";
        settings = lib.mkOption {
          type = lib.types.attrs;
          default = { };
          description = ''
            Host-specific niri settings merged over the shared defaults, e.g.
            monitor outputs and GPU debug options.
          '';
        };
        wallpaper = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = null;
          description = ''
            Absolute path to the desktop wallpaper. Defaults to
            theme.defaultWallpaper; set it to config.stylix.image to match
            modules.wallpaper.desktop.
          '';
        };
      };
      config = lib.mkIf config.modules.niri.enable {
        programs.niri.enable = true;
        environment.systemPackages = [ pkgs.playerctl ];
        programs.niri.package = mkNiri {
          inherit pkgs;
          settings = config.modules.niri.settings;
          wallpaper = config.modules.niri.wallpaper;
        };
      };
    };
}
