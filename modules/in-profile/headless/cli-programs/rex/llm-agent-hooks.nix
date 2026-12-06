{ lib, ... }:
let
  codexHookModule =
    { pkgs, ... }:
    {
      my.codex.managedHooks.rex-session-start = {
        events = [ "SessionStart" ];
        timeout = 5;
        statusMessage = "Loading Rex terminal context";
        command = pkgs.writeShellScript "rex-session-start-codex" ''
          rex __internal session-start --agent codex --feature-session-naming=false 2>/dev/null || true
        '';
      };
    };
in
{
  flake.nixosModules.cli-programs = codexHookModule;
  flake.darwinModules.cli-programs = codexHookModule;

  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      programs.claude-code.settings.hooks.SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = "/bin/sh -c 'rex __internal session-start --agent claude --feature-session-naming=false 2>/dev/null || true'";
              timeout = 5;
            }
          ];
        }
      ];

      my.antigravity.hooks.rex-session-start.SessionStart = [
        {
          type = "command";
          command = toString (
            pkgs.writeShellScript "rex-session-start-agy" ''
              ctx="$(rex __internal session-start --agent antigravity --feature-session-naming=false 2>/dev/null || true)"
              if [ -n "$ctx" ]; then
                ${lib.getExe pkgs.jq} -n --arg msg "$ctx" '{ injectSteps: [ { systemMessage: { systemMessage: $msg } } ] }'
              else
                printf '{}\n'
              fi
            ''
          );
          timeout = 5;
        }
      ];
    };
}
