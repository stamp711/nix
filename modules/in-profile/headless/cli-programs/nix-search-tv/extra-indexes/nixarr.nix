{ inputs, ... }:
{
  flake.homeModules.cli-programs =
    { lib, pkgs, ... }:
    {
      programs.nix-search-tv.settings.experimental.options_file = {
        # nixarr imports vpn-confinement, whose options lack descriptions; render only nixarr's tree.
        nixarr =
          let
            eval = lib.evalModules {
              modules = [
                inputs.nixarr.nixosModules.default
                {
                  _module.check = false;
                  _module.args.pkgs = pkgs;
                }
              ];
            };
          in
          "${
            (pkgs.nixosOptionsDoc {
              options = { inherit (eval.options) nixarr; };
              warningsAreErrors = false;
            }).optionsJSON
          }/share/doc/nixos/options.json";
      };
    };
}
