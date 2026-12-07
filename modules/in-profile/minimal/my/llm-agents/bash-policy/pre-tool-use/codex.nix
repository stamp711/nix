{ lib, ... }:
let
  codex =
    { config, pkgs, ... }:
    lib.mkIf (config.my.llm-agents.bash-policy.rules != { }) {
      my.codex.managedHooks.bash-policy = {
        events = [ "PreToolUse" ];
        # In a hook payload codex calls all of its shell tools `Bash`, code mode included.
        matcher = "Bash";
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
      };
    };
in
{
  flake.nixosModules.my = codex;
  flake.darwinModules.my = codex;
}
