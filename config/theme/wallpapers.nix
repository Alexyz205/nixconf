# Ultrawide (5120x2160) GTA VI artwork, auto-discovered from ./wallpapers.
# Drop a JPEG in that directory and it becomes selectable; remove one and its
# entry disappears. Keys are the filename without `.jpg`.
let
  entries = builtins.readDir ./wallpapers;
  files = builtins.filter (
    name: entries.${name} == "regular" && builtins.match ".*\\.jpg" name != null
  ) (builtins.attrNames entries);
in
builtins.listToAttrs (
  map (file: {
    name = builtins.substring 0 (builtins.stringLength file - 4) file;
    value = ./wallpapers + "/${file}";
  }) files
)
