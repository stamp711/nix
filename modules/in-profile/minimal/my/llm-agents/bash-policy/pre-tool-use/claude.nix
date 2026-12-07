{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    lib.mkIf (config.my.llm-agents.bash-policy.rules != { }) {
      programs.claude-code.settings.hooks.PreToolUse = [
        {
          matcher = "Bash";
          hooks = [
            {
              type = "command";
              command = lib.getExe (
                pkgs.writeShellApplication {
                  name = "bash-policy-hook";
                  runtimeInputs = [
                    pkgs.jq
                    config.my.llm-agents.bash-policy.check
                  ];
                  text = builtins.readFile ./hook.sh;
                }
              );
            }
          ];
        }
      ];
    };
}
