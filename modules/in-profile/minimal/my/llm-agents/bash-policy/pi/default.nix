{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    lib.mkIf (config.programs.pi-coding-agent.enable && config.my.llm-agents.bash-policy.rules != { }) {
      home.file."${config.programs.pi-coding-agent.configDir}/extensions/bash-policy.ts".source =
        pkgs.replaceVars ./bash-policy.ts
          {
            bashPolicyCheck = lib.getExe config.my.llm-agents.bash-policy.check;
          };
    };
}
