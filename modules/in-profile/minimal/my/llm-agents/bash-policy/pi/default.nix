{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    let
      mkExtension =
        piPackage:
        pkgs.replaceVars ./bash-policy.ts {
          inherit piPackage;
          bashPolicyCheck = lib.getExe config.my.llm-agents.bash-policy.check;
        };
    in
    lib.mkIf (config.my.llm-agents.bash-policy.rules != { }) {
      home.file = {
        "${config.my.omp.configDir}/extensions/bash-policy.ts" = lib.mkIf config.my.omp.enable {
          source = mkExtension "@oh-my-pi/pi-coding-agent";
        };
        "${config.programs.pi-coding-agent.configDir}/extensions/bash-policy.ts" =
          lib.mkIf config.programs.pi-coding-agent.enable
            {
              source = mkExtension "@earendil-works/pi-coding-agent";
            };
      };
    };
}
