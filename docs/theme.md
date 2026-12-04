# Theme

Every NixOS host and home-manager profile uses **one palette**: Catppuccin
Macchiato (`config/theme/catppuccin-macchiato.nix`), selected by
`config/theme/default.nix`. There is no alternate theme or fallback palette.

nix-darwin hosts are not themed. There is no darwin theme module and no
wallpaper management; macOS appearance is left to `modules/darwin/defaults.nix`
(Dark mode), and wallpapers are set manually in System Settings.

## Layout

| File                                    | Purpose                                             |
| --------------------------------------- | --------------------------------------------------- |
| `config/theme/default.nix`              | Active palette + wallpaper catalog re-export.       |
| `config/theme/catppuccin-macchiato.nix` | Catppuccin Macchiato palette (official hex values). |
| `config/theme/recolor.nix`              | Maps upstream Mocha assets to Macchiato (FreeCAD).  |
| `config/theme/wallpapers.nix`           | Ultrawide (5120x2160) GTA VI wallpaper catalog.     |
| `config/theme/wallpapers/`              | The wallpaper JPEGs (kept unchanged).               |

The palette exposes:

- semantic names: `base`, `text`, `mauve`, `surface0`, ...
- `raw` (bare hex), `base16` (Stylix), `ansi` (terminals)
- `name`, `slug`, `polarity`, `gradient`

## Tools

Every tool with a theme or cursor follows Catppuccin Macchiato:

| Tool           | Source                                                    |
| -------------- | --------------------------------------------------------- |
| Bat            | `config/bat/themes/Catppuccin Macchiato.tmTheme`          |
| btop           | Generated from the palette (`catppuccin-macchiato.theme`) |
| Chromium       | `BrowserThemeColor` from the palette                      |
| Delta          | Generated `[delta "catppuccin-macchiato"]` section        |
| eza            | Generated `theme.yml` from the palette                    |
| Ghostty        | Generated theme `catppuccin-macchiato`                    |
| hyprlock       | Palette colors + selected lock wallpaper                  |
| LazyVim/Neovim | `catppuccin` plugin, `flavour = "macchiato"`              |
| lazygit        | Palette-driven `gui.theme`                                |
| lazydocker     | Palette-driven `gui.theme`                                |
| niri           | Palette-driven borders/focus ring                         |
| Noctalia       | Palette-driven custom palette                             |
| OpenCode       | `config/opencode/themes/catppuccin-macchiato.json`        |
| Starship       | Palette-driven prompt                                     |
| Television     | `config/television/themes/catppuccin-macchiato.toml`      |
| tmux           | Catppuccin plugin, `@catppuccin_flavor "macchiato"`       |
| Yazi           | Palette-driven `theme` and `theme.git`                    |
| Blender        | Upstream `Catppuccin_Macchiato.xml`                       |
| FreeCAD        | Upstream Catppuccin pack recolored to Macchiato           |
| Thunderbird    | Upstream `macchiato-mauve.xpi`                            |
| Cursors        | `pkgs.catppuccin-cursors.macchiatoPink`                   |

Stylix's automatic targets are enabled for every supported app, so apps without
a hand-written module also follow Macchiato. Other themes are removed.

## Wallpapers (NixOS)

`config/theme/wallpapers.nix` is the GTA VI catalog; keys are stable names. The
`wallpaper` module picks two of them:

```nix
modules.wallpaper = {
  desktop = "official-cover-art";       # niri, greeter, stylix
  lock = "jason-lucia-lock-and-load";   # hyprlock
};
```

Defaults come from `theme.defaultWallpaper` / `theme.defaultLockWallpaper`.
Every catalog entry is installed under `~/Pictures/Wallpapers/`, plus
`desktop.jpg` and `lock.jpg` as stable aliases. `modules.wallpaper.desktop`
drives `stylix.image`, niri, the greeter, and the Chromium picker;
`modules.wallpaper.lock` drives hyprlock. The wallpaper artwork is intentionally
independent of the palette and stays as-is.

List the available names with:

```sh
nix eval --impure --raw --expr 'let t = import ./config/theme/default.nix; in builtins.concatStringsSep "\n" t.wallpaperNames'
```

## Chromium

Chromium cannot use the artwork through enterprise policy. The module sets
`BrowserThemeColor` from the Macchiato palette, and enables
`NTPCustomBackgroundEnabled`; pick any file under `~/Pictures/Wallpapers/` (or
`desktop.jpg`) in Customize Chrome.

## Derived assets

A few files keep a static copy of the palette (they are dotfiles, not generated
at build time):

- `config/television/themes/catppuccin-macchiato.toml`
- `config/opencode/themes/catppuccin-macchiato.json`
- `config/ghostty/themes/catppuccin-macchiato`
- `config/bat/themes/Catppuccin Macchiato.tmTheme`

FreeCAD's upstream pack is Mocha-only, so `config/theme/recolor.nix` remaps its
hex values to Macchiato at build time. Bat, Blender and Thunderbird use native
Catppuccin Macchiato assets.
