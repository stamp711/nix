# TODO: remove once Home Manager's programs.antigravity-cli supports hooks.
{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    let
      jsonFormat = pkgs.formats.json { };
      cfg = config.my.antigravity.hooks;
    in
    {
      options.my.antigravity.hooks = lib.mkOption {
        inherit (jsonFormat) type;
        default = { };
        description = "Named Antigravity lifecycle hooks written to {file}`~/.gemini/config/hooks.json`.";
      };

      config = lib.mkIf (cfg != { }) {
        home.file.".gemini/config/hooks.json".source = jsonFormat.generate "antigravity-hooks.json" cfg;
      };
    };
}
