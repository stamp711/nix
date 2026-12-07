{ inputs, lib, ... }:
{
  # This consumer can be imported without enabling the proxy service.
  flake.homeModules.personal =
    { config, pkgs, ... }:
    let
      # Fill reasoning/efforts/image capabilities from models.dev when Bifrost omits them (e.g. openai/*).
      # Drop once Bifrost or upstream pi-bifrost-provider provides them natively.
      piBifrostProvider = pkgs.applyPatches {
        name = "pi-bifrost-provider";
        src = inputs.pi-bifrost-provider;
        patches = [ ./pi-bifrost-provider-models-dev-capabilities.patch ];
        patchFlags = [
          "-p1"
          "--fuzz=0"
        ];
      };
    in
    lib.mkIf config.programs.pi-coding-agent.enable {
      home.file."${config.programs.pi-coding-agent.configDir}/extensions/pi-bifrost-provider".source =
        piBifrostProvider;
    };
}
