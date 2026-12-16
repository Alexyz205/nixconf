{
  lib,
  self,
  ...
}:
let
  apps = {
    photocraft.label = "PhotoCraft image editor";
    lightcraft.label = "LightCraft photo library and raw developer";
    pdfcraft.label = "PDFCraft PDF workbench";
    filmcraft.label = "FilmCraft video editor";
    wordcraft.label = "WordCraft word processor";
    gridcraft.label = "GridCraft spreadsheet";
    cadcraft.label = "CADCraft CAD and drafting";
    deckcraft.label = "DeckCraft presentations";
    soundcraft.label = "SoundCraft audio workstation";
  };

  mkFeature =
    target: name:
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.modules.${name}.enable = lib.mkEnableOption apps.${name}.label;
      config = lib.mkIf config.modules.${name}.enable (
        lib.setAttrByPath (lib.splitString "." target) [
          self.packages.${pkgs.stdenv.hostPlatform.system}.${name}
        ]
      );
    };
in
{
  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    lib.optionalAttrs (system == "x86_64-linux") {
      packages = lib.genAttrs (builtins.attrNames apps) (name: pkgs.${name});
    };

  nixconf.artcraftNames = builtins.attrNames apps;

  nixconf.modules = {
    nixos = builtins.mapAttrs (name: _: mkFeature "environment.systemPackages" name) apps;
    homeManager = builtins.mapAttrs (name: _: mkFeature "home.packages" name) apps;
  };
}
