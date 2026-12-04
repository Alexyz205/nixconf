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

      noctaliaBin = pkgs.lib.getExe pkgs.noctalia;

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

      # Digits map only to declared named workspaces: niri does not create an
      # undeclared workspace on `focus-workspace "name"`, so a Mod+4 bind for a
      # missing "4" would silently do nothing. Everything past "game" stays
      # dynamic (Mod+U/I, Page Up/Down).
      workspaceNames = [
        "dev"
        "main"
        "game"
      ];

      workspaceBinds =
        pkgs.lib.listToAttrs (
          pkgs.lib.imap0 (i: name: {
            name = "Mod+${toString (i + 1)}";
            value = ws name;
          }) workspaceNames
        )
        // pkgs.lib.listToAttrs (
          pkgs.lib.imap0 (i: name: {
            name = "Mod+Shift+${toString (i + 1)}";
            value = {
              move-column-to-workspace = name;
            };
          }) workspaceNames
        );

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
            dwt = _: { };
            drag-lock = _: { };
          };
          mouse.accel-profile = "flat";
          workspace-auto-back-and-forth = _: { };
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
            spawn-sh = "${noctaliaBin} msg panel-toggle launcher";
          };
          "Mod+Space" = hotkey "Run an Application" {
            spawn-sh = "${noctaliaBin} msg panel-toggle launcher";
          };
          "Mod+Shift+Comma" = hotkey "Control Center" {
            spawn-sh = "${noctaliaBin} msg panel-toggle control-center";
          };
          "Mod+Ctrl+Comma" = hotkey "Noctalia Settings" {
            spawn-sh = "${noctaliaBin} msg settings-toggle";
          };
          "Mod+S" = hotkey "Open Browser" { spawn-sh = pkgs.lib.getExe pkgs.chromium; };
          "Mod+Ctrl+V" = hotkey "Clipboard history" {
            spawn-sh = "${noctaliaBin} msg panel-toggle clipboard";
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

          "Mod+Home".focus-column-first = _: { };
          "Mod+End".focus-column-last = _: { };
          "Mod+Ctrl+Home".move-column-to-first = _: { };
          "Mod+Ctrl+End".move-column-to-last = _: { };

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

          # Screenshots. Noctalia owns region/fullscreen capture (annotate,
          # save to ~/Pictures/Screenshots, clipboard). niri keeps the window
          # capture because Noctalia has no per-window IPC.
          "Print" = hotkey "Screenshot region" {
            spawn-sh = "${noctaliaBin} msg screenshot-region";
          };
          "Ctrl+Print" = hotkey "Screenshot fullscreen" {
            spawn-sh = "${noctaliaBin} msg screenshot-fullscreen";
          };
          "Alt+Print" = hotkey "Screenshot window" { screenshot-window = _: { }; };

          # System.
          "Mod+Escape" = _: {
            props."allow-inhibiting" = false;
            content.toggle-keyboard-shortcuts-inhibit = _: { };
          };
          "Mod+Shift+E" = hotkey "Exit niri" { quit = _: { }; };
          "Mod+Shift+Q" = _: { content.quit = _: { }; };
          "Mod+Shift+P" = hotkey "Power off monitors" { power-off-monitors = _: { }; };
          "Mod+Alt+L" = hotkey "Session menu" {
            spawn-sh = "${noctaliaBin} msg panel-toggle session";
          };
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

          # Volume. Noctalia shows its OSD; the wpctl fallback keeps the keys
          # working while the shell is restarting.
          "XF86AudioRaiseVolume" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${noctaliaBin} msg volume-up || wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%+";
          };
          "XF86AudioLowerVolume" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${noctaliaBin} msg volume-down || wpctl set-volume -l 1.5 @DEFAULT_AUDIO_SINK@ 5%-";
          };
          "XF86AudioMute" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${noctaliaBin} msg volume-mute || wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
          };
          "XF86AudioMicMute" = _: {
            props."allow-when-locked" = true;
            content.spawn-sh = "${noctaliaBin} msg mic-mute || wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle";
          };
          "XF86MonBrightnessUp" = _: {
            content.spawn-sh = "${noctaliaBin} msg brightness-up";
          };
          "XF86MonBrightnessDown" = _: {
            content.spawn-sh = "${noctaliaBin} msg brightness-down";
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
        }
        // workspaceBinds;

        layout = {
          gaps = 5;
          center-focused-column = "on-overflow";
          always-center-single-column = _: { };
          default-column-width = {
            proportion = 0.5;
          };
          preset-column-widths = [
            { proportion = 0.25; }
            { proportion = 0.33333; }
            { proportion = 0.5; }
            { proportion = 0.66667; }
            { proportion = 0.75; }
          ];
          background-color = "transparent";
          focus-ring = {
            width = 2;
            active-color = palette.mauve;
            inactive-color = palette.surface0;
          };
          shadow = {
            on = _: { };
            softness = 30;
            spread = 5;
            offset = _: {
              props = {
                x = 0;
                y = 5;
              };
            };
            color = "#00000070";
          };
          tab-indicator = {
            hide-when-single-tab = _: { };
            place-within-column = _: { };
            gap = 4;
            width = 3;
            position = "right";
          };
        };
        cursor = {
          xcursor-size = 24;
          hide-after-inactive-ms = 1500;
        };
        hotkey-overlay.skip-at-startup = _: { };
        overview = {
          zoom = 0.5;
          backdrop-color = palette.base;
          workspace-shadow.off = _: { };
        };
        blur = {
          passes = 3;
          offset = 3.0;
          noise = 0.03;
          saturation = 1.2;
        };
        screenshot-path = "~/Pictures/Screenshots/niri_%Y-%m-%d_%H-%M-%S.png";
        layer-rules = [
          {
            matches = [ { namespace = "^swaybg$"; } ];
            place-within-backdrop = true;
          }
          {
            # Noctalia publishes blur regions on its bar/panels/OSD. xray=false
            # blurs the actual content behind them instead of the wallpaper.
            matches = [
              { namespace = "^noctalia-(bar-[^\"]+|notification|dock|panel|attached-panel|osd)$"; }
            ];
            background-effect = {
              blur = true;
              xray = false;
            };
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
            background-effect = {
              blur = true;
              xray = true;
            };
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
            # Noctalia's Settings window is a normal toplevel; open it floating
            # at a stable size with the same blur as the shell panels.
            matches = [ { app-id = "^dev\\.noctalia\\.Noctalia$"; } ];
            open-floating = true;
            default-column-width = {
              fixed = 1080;
            };
            default-window-height = {
              fixed = 920;
            };
            background-effect = {
              blur = true;
              xray = false;
            };
          }
          {
            # Picture-in-Picture is a small always-on-top surface; keep it out
            # of the tiling layout for Chromium and Firefox.
            matches = [ { title = "^Picture-in-Picture$"; } ];
            open-floating = true;
            default-column-width = {
              fixed = 480;
            };
            default-window-height = {
              fixed = 270;
            };
          }
          {
            # Never leak password-manager contents into a portal screencast
            # (Discord, Moonlight, OBS). Keep "screencast" rather than
            # "screen-capture" so the Noctalia annotator still works.
            matches = [
              { app-id = "(?i)bitwarden"; }
              { app-id = "^org\\.keepassxc\\.KeePassXC$"; }
            ];
            block-out-from = "screencast";
          }
          {
            matches = [ { } ];
            geometry-corner-radius = 20.0;
            clip-to-geometry = true;
          }
        ];

        xwayland-satellite.path = pkgs.lib.getExe pkgs.xwayland-satellite;
        spawn-at-startup = [
          noctaliaBin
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
