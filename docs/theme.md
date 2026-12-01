# Theme

The NixOS hosts and home-manager profiles are themed from one palette,
`config/theme/default.nix`, and one wallpaper catalog,
`config/theme/wallpapers.nix`.

nix-darwin hosts are not themed. There is no darwin theme module and no
wallpaper management; macOS appearance is left to `modules/darwin/defaults.nix`
(Dark mode), and wallpapers are set manually in System Settings.

## Layout

| File                                | Purpose                                                                               |
| ----------------------------------- | ------------------------------------------------------------------------------------- |
| `config/theme/default.nix`          | Active theme selector; re-exports the palette, wallpaper catalog, and recolor helper. |
| `config/theme/vice.nix`             | Vice City dark palette built from the GTA 6 logo gradient.                            |
| `config/theme/gta-gradients.nix`    | Exact Grabient samplings of the GTA 6 logo gradient + Violet to pink sunset.          |
| `config/theme/wallpapers.nix`       | Ultrawide (5120x2160) GTA VI wallpaper catalog.                                       |
| `config/theme/wallpapers/`          | The wallpaper JPEGs.                                                                  |
| `config/theme/catppuccin-mocha.nix` | Previous Catppuccin Mocha palette, kept as a drop-in fallback.                        |
| `config/theme/recolor.nix`          | Rewrites Catppuccin hex values in upstream assets to the active palette.              |

The active palette (`vice`) exposes:

- semantic names: `bg`, `fg`, `accentPink`, `accentMint`, ...
- Catppuccin-compatible aliases: `base`, `text`, `mauve`, `surface0`, ...
- `raw` (bare hex), `base16` (stylix), `ansi` (terminals)
- `name`, `slug`, `polarity`, `gradient`, `gradients`

The `catppuccin-mocha` fallback keeps only the Catppuccin-compatible aliases
(no semantic names or `gradients`); that is enough for the modules and stylix.

## GTA gradients

`gta-gradients.nix` stores two exact Grabient samplings:

- `logo` — the GTA 6 logo gradient, 32 stops (orange → pink → purple → blue).
- `sunset` — "Violet to pink sunset", 8 stops, used for shades the logo does
  not cover.

`vice.nix` exposes both the exact logo gradient (`gradient`) and the full
samplings (`gradients`). The accent roles used by the UI are hand-tuned variants
sampled from those ramps: kept close to the brand colors, but adjusted so text
and diffs stay readable on the dark surfaces. Surfaces and text use a dark
indigo ramp because both gradients are bright accent ramps.

## Wallpapers (NixOS)

`config/theme/wallpapers.nix` is the list; keys are stable names. The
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
`modules.wallpaper.lock` drives hyprlock.

List the available names with:

```sh
nix eval --impure --raw --expr 'let t = import ./config/theme/default.nix; in builtins.concatStringsSep "\n" t.wallpaperNames'
```

## Chromium

Chromium cannot use the artwork through enterprise policy. The module sets
`BrowserThemeColor` so Chromium generates a native theme from the palette base
color, and enables `NTPCustomBackgroundEnabled`; pick any file under
`~/Pictures/Wallpapers/` (or `desktop.jpg`) in Customize Chrome.

## Derived assets

These files keep a static copy of the palette (they are dotfiles, not generated
at build time):

- `config/lazyvim/plugins/colorscheme.lua` (Catppuccin.nvim `color_overrides`)
- `config/television/themes/vice.toml`
- `config/opencode/themes/vice.json`

Update them when `config/theme/vice.nix` changes. Bat, Blender, FreeCAD, and
Thunderbird assets are recolored at build time from upstream Catppuccin
releases, so they never need hand-editing.

## Adding a theme

1. Create `config/theme/<name>.nix` following the API above (semantic names plus
   the 26 Catppuccin-compatible aliases).
2. Point `config/theme/default.nix` at it.
3. If the palette is not Catppuccin-derived, skip `mkRecolor` consumers or
   replace them with native themes.
