_:
let
  palette = import ../../config/theme;

  # Noctalia v5 custom palette (format 2). Kept in sync with the rest of the
  # system through config/theme/default.nix.
  noctaliaPalette = {
    version = 2;
    base = palette.name;
    dark = {
      primary = palette.mauve;
      on_primary = palette.base;
      secondary = palette.subtext0;
      on_secondary = palette.base;
      tertiary = palette.lavender;
      on_tertiary = palette.base;
      error = palette.red;
      on_error = palette.base;
      surface = palette.base;
      on_surface = palette.text;
      surface_container = palette.surface0;
      on_surface_variant = palette.subtext0;
      outline_variant = palette.overlay1;
      shadow = "#000000";
      hover = palette.mauve;
      on_hover = palette.base;
      terminal = {
        background = palette.base;
        foreground = palette.text;
        cursor = palette.rosewater;
        cursor_text = palette.base;
        selection_bg = palette.surface1;
        selection_fg = palette.text;
        normal = {
          inherit (palette)
            red
            green
            yellow
            blue
            ;
          black = palette.surface1;
          magenta = palette.pink;
          cyan = palette.teal;
          white = palette.subtext0;
        };
        bright = {
          inherit (palette)
            red
            green
            yellow
            blue
            ;
          black = palette.surface2;
          magenta = palette.pink;
          cyan = palette.teal;
          white = palette.subtext1;
        };
      };
    };
  };

  # Noctalia v5 reads TOML from ~/.config/noctalia. v4 JSON settings do not
  # migrate, so this is a fresh config on the v5 schema. Niri renders the
  # wallpaper via swaybg, so Noctalia's wallpaper/backdrop stay off.
  noctaliaConfig = ''
    [theme]
    mode = "dark"
    shell_mode = "dark"
    source = "custom"
    custom_palette = "${palette.slug}"

    # Stylix already themes GTK/Qt/terminals declaratively, so Noctalia must not
    # rewrite those same app configs behind its back.
    [theme.templates]
    enable_builtin_templates = false
    enable_community_templates = false
    builtin_ids = []
    community_ids = []

    [shell]
    clipboard_enabled = true
    clipboard_history_max_entries = 100
    setup_wizard_enabled = false
    niri_overview_type_to_launch_enabled = true
    niri_overview_close_on_launch_enabled = true
    settings_window_translucent = true
    launch_apps_as_systemd_services = true

    # Glass panels. Noctalia requests compositor blur; niri applies it with
    # xray=false through the noctalia layer rule in modules/desktop/niri.nix.
    [shell.panel]
    transparency_mode = "glass"
    borders = true
    border_color = "outline_variant"
    border_width = 1.0
    shadow = true

    [shell.screenshot]
    save_to_file = true
    directory = "~/Pictures/Screenshots"
    filename_pattern = "screenshot_%Y%m%d_%H%M%S"
    format = "png"
    copy_to_clipboard = true
    annotate = true
    freeze_screen = true
    show_cursor = false
    region_modifier = "none"
    show_region_hint = true
    show_region_dimensions = true

    # niri has a single ext-session-lock slot. hyprlock/swayidle own it
    # (modules/desktop/lock.nix); enabling Noctalia's lockscreen too makes the
    # two clients race, and one is refused after every idle/suspend.
    [lockscreen]
    enabled = false

    [bar.default]
    position = "top"
    enabled = true
    reserve_space = true
    margin_ends = 0
    margin_edge = 0
    radius = 0
    concave_edge_corners = false
    background_opacity = 0.78
    compositor_blur = true
    start = ["workspaces", "sysmon"]
    end = ["media", "tray", "notifications", "volume", "clock", "control-center"]

    # Both hosts are desktops: no system battery. The monitor tab is kept
    # because DDC/CI brightness is enabled below; drop "monitor" again if
    # `ddcutil detect` finds nothing on the MSI MAG401QR.
    [control_center]
    hidden_tabs = ["power"]

    [[control_center.shortcuts]]
    type = "wifi"

    [[control_center.shortcuts]]
    type = "bluetooth"

    [[control_center.shortcuts]]
    type = "nightlight"

    [[control_center.shortcuts]]
    type = "notification"

    [[control_center.shortcuts]]
    type = "caffeine"

    [[control_center.shortcuts]]
    type = "noctalia/screen_recorder:toggle"

    [dock]
    enabled = false

    [wallpaper]
    enabled = false

    [backdrop]
    enabled = false

    # Approximate coordinates from the public IP; weather uses the same source.
    [location]
    auto_locate = true

    [weather]
    enabled = true
    refresh_minutes = 30
    unit = "metric"
    effects = false

    # Match the 150% ceiling used by the niri volume binds.
    [audio]
    enable_overdrive = true

    # Scheduled from [location] (auto_locate); niri implements gamma-control.
    [nightlight]
    enabled = true
    force = false
    temperature_day = 6500
    temperature_night = 4000

    # DDC/CI brightness for the desktop monitor. Requires hardware.i2c and the
    # ddcutil udev rules on the workstation host.
    [brightness]
    enable_ddcutil = true

    [plugins]
    enabled = ["noctalia/screen_recorder"]
    auto_update = "official"

    [plugin_settings."noctalia/screen_recorder"]
    video_source = "portal"
    frame_rate = 60
    video_codec = "hevc"
    video_encoder = "gpu"
    directory = "~/Videos/Recordings"
    filename_pattern = "recording_%Y%m%d_%H%M%S"
    audio_source = "default_output"
    show_cursor = false
    replay_enabled = true
    replay_duration = 60
    replay_storage = "ram"

    # Floating desktop widgets. Coordinates are logical pixels on the primary
    # monitor; omit `output` so the first available monitor is used on both
    # hosts. Cards share theme surface roles with the bar/panels.
    [desktop_widgets]
    enabled = true
    schema_version = 2
    widget_order = [
      "clock_main",
      "weather_main",
      "calendar_main",
      "sysmon_main",
      "media_main",
      "audio_main",
    ]

    [desktop_widgets.grid]
    visible = false
    cell_size = 16
    major_interval = 4

    [desktop_widgets.widget.clock_main]
    type = "clock"
    cx = 260.0
    cy = 190.0
    box_width = 0.0
    box_height = 0.0
    rotation = 0.0

    [desktop_widgets.widget.clock_main.settings]
    clock_style = "digital"
    format = "{:%H:%M}"
    center_text = true
    background = true
    background_color = "surface_container"
    background_opacity = 0.72
    background_radius = 22.0
    background_padding = 18.0
    color = "primary"
    shadow = true

    [desktop_widgets.widget.weather_main]
    type = "weather"
    cx = 260.0
    cy = 410.0
    box_width = 0.0
    box_height = 0.0
    rotation = 0.0

    [desktop_widgets.widget.weather_main.settings]
    show_forecast = true
    forecast_days = 3
    background = true
    background_color = "surface_container"
    background_opacity = 0.72
    background_radius = 22.0
    background_padding = 16.0
    color = "on_surface"
    shadow = true

    [desktop_widgets.widget.calendar_main]
    type = "calendar"
    cx = 3070.0
    cy = 320.0
    box_width = 0.0
    box_height = 0.0
    rotation = 0.0

    [desktop_widgets.widget.calendar_main.settings]
    show_events = true
    show_week_numbers = false
    show_events_location = false
    background = true
    background_color = "surface_container"
    background_opacity = 0.72
    background_radius = 22.0
    background_padding = 16.0

    [desktop_widgets.widget.sysmon_main]
    type = "sysmon"
    cx = 280.0
    cy = 1290.0
    box_width = 0.0
    box_height = 0.0
    rotation = 0.0

    [desktop_widgets.widget.sysmon_main.settings]
    display = "graph"
    stat = "cpu_usage"
    stat2 = "cpu_temp"
    color = "primary"
    color2 = "secondary"
    show_label = true
    shadow = true
    background = true
    background_color = "surface_container"
    background_opacity = 0.72
    background_radius = 22.0
    background_padding = 14.0

    [desktop_widgets.widget.media_main]
    type = "media_player"
    cx = 3060.0
    cy = 1280.0
    box_width = 0.0
    box_height = 0.0
    rotation = 0.0

    [desktop_widgets.widget.media_main.settings]
    layout = "horizontal"
    album_art_background = true
    album_art_blur = 32
    audio_visualizer = false
    hide_when_no_media = true
    background = true
    background_color = "surface_container"
    background_opacity = 0.72
    background_radius = 22.0
    background_padding = 16.0
    color = "on_surface"
    shadow = true

    [desktop_widgets.widget.audio_main]
    type = "audio_visualizer"
    cx = 1720.0
    cy = 1350.0
    box_width = 900.0
    box_height = 90.0
    rotation = 0.0

    [desktop_widgets.widget.audio_main.settings]
    bands = 48
    mirrored = true
    centered = true
    show_wave = true
    show_when_idle = false
    color_1 = "primary"
    color_2 = "secondary"
    background = false
  '';
in
{
  nixconf.modules.nixos.noctalia =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.noctalia = {
        enable = lib.mkEnableOption "Noctalia Shell bar";
        users = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ config.modules.users.userName ];
          description = "Users that receive the Noctalia bar configuration.";
        };
      };
      config = lib.mkIf config.modules.noctalia.enable {
        environment.systemPackages = [ pkgs.noctalia ];
        home-manager.users = lib.genAttrs config.modules.noctalia.users (_: {
          xdg.configFile = {
            "noctalia/config.toml".text = noctaliaConfig;
            "noctalia/palettes/${palette.slug}.json".text = builtins.toJSON noctaliaPalette;
          };
          # Runtime dependencies for Noctalia services and the screen recorder
          # plugin (gpu-screen-recorder + slurp), plus DDC/CI brightness.
          home.packages = [
            pkgs.gpu-screen-recorder
            pkgs.slurp
            pkgs.ddcutil
          ];

          # Start Noctalia from systemd instead of niri's spawn-at-startup:
          # own cgroup, restart on failure, and ordered before
          # graphical-session.target so XDG autostart apps see the tray.
          systemd.user.services.noctalia = {
            Unit = {
              Description = "Noctalia Wayland shell";
              Documentation = [ "https://docs.noctalia.dev/v5/" ];
              PartOf = [ "graphical-session.target" ];
              After = [ "niri.service" ];
              Before = [ "graphical-session.target" ];
            };
            Service = {
              Type = "notify";
              ExecStart = lib.getExe pkgs.noctalia;
              Restart = "on-failure";
              RestartSec = 2;
            };
            Install.WantedBy = [ "niri.service" ];
          };
        });
      };
    };
}
