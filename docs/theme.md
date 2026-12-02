# Theme

The NixOS hosts and home-manager profiles use **one palette**: Vice City
(`config/theme/vice.nix`), selected by `config/theme/default.nix`. There is no
alternate theme or fallback palette.

nix-darwin hosts are not themed. There is no darwin theme module and no
wallpaper management; macOS appearance is left to `modules/darwin/defaults.nix`
(Dark mode), and wallpapers are set manually in System Settings.

## Layout

| File                             | Purpose                                                       |
| -------------------------------- | ------------------------------------------------------------- |
| `config/theme/default.nix`       | Active palette + wallpaper catalog re-export.                 |
| `config/theme/vice.nix`          | Vice City dark palette built from the GTA 6 logo gradient.    |
| `config/theme/gta-gradients.nix` | Exact Grabient samplings of the GTA 6 logo gradient + sunset. |
| `config/theme/wallpapers.nix`    | Ultrawide (5120x2160) GTA VI wallpaper catalog.               |
| `config/theme/wallpapers/`       | The wallpaper JPEGs.                                          |

The palette exposes:

- semantic names: `bg`, `fg`, `accentPink`, `accentMint`, ...
- compatibility aliases used by existing modules: `base`, `text`, `mauve`, ...
- `raw` (bare hex), `base16` (Stylix), `ansi` (terminals)
- `name`, `slug`, `polarity`, `gradient`, `gradients`

The shell and desktop apps (Starship, bat, btop, Ghostty, tmux, yazi, lazygit,
Noctalia, Chromium, niri, eza, delta, hyprlock) use the Vice City palette
directly. Stylix's automatic targets are enabled for every supported app, so
apps without a hand-written module follow the same palette. Catppuccin and all
other themes are removed.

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
`BrowserThemeColor` from the Vice City palette, and enables
`NTPCustomBackgroundEnabled`; pick any file under `~/Pictures/Wallpapers/` (or
`desktop.jpg`) in Customize Chrome.

## Derived assets

A few files keep a static copy of the palette (they are dotfiles, not generated
at build time):

- `config/lazyvim/lua/vice.lua` (base16 colors for `mini.base16`)
- `config/television/themes/vice.toml`
- `config/opencode/themes/vice.json`

The bat theme is generated at build time from Stylix's base16 template with the
Vice City colors, so it follows `config/theme/vice.nix` automatically.
