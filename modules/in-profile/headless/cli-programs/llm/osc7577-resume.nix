# Report agent sessions via OSC 7577 so terminals (Rex, Herdr, ...) can resume them after a restart.
# Pi (>= 1.7.0) and omp emit OSC 7577 natively and need no hook here.
# TODO: drop each agent entry once that CLI emits OSC 7577 natively.
{ lib, ... }:
let
  mkResumeHook =
    {
      pkgs,
      name,
      idField,
      command,
      jsonOutput ? false,
    }:
    pkgs.writeShellApplication {
      inherit name;
      runtimeInputs = [
        pkgs.jq
        pkgs.my.osc7577-report
      ];
      text = ''
        if [ -n "''${OSC7577_TOKEN:-}" ]; then
          id=$(jq -r '.${idField} // empty' || true)
          if [ -n "$id" ]; then
            osc7577-report "''${OSC7577_OWNER_PID:-$PPID}" ${lib.escapeShellArgs command} "$id"
          fi
        fi
        ${lib.optionalString jsonOutput "printf '{}\\n'"}
      '';
    };

  codexHookModule =
    { pkgs, ... }:
    {
      my.codex.managedHooks.osc7577-resume = {
        events = [ "SessionStart" ];
        timeout = 5;
        # Codex execs managed hooks directly, so $PPID is already Codex's PID.
        command = lib.getExe (mkResumeHook {
          inherit pkgs;
          name = "osc7577-resume-codex";
          idField = "session_id";
          command = [
            "codex"
            "resume"
          ];
        });
      };
    };
in
{
  flake.nixosModules.cli-programs = codexHookModule;
  flake.darwinModules.cli-programs = codexHookModule;

  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      # Claude and agy run hooks via `sh -c`, so capture their PID before entering the script.
      programs.claude-code.settings.hooks.SessionStart = [
        {
          hooks = [
            {
              type = "command";
              command = ''OSC7577_OWNER_PID="''${PPID:-}" ${
                lib.getExe (mkResumeHook {
                  inherit pkgs;
                  name = "osc7577-resume-claude";
                  idField = "session_id";
                  command = [
                    "claude"
                    "--resume"
                  ];
                })
              }'';
              timeout = 5;
            }
          ];
        }
      ];

      my.antigravity.hooks.osc7577-resume.SessionStart = [
        {
          type = "command";
          command = ''OSC7577_OWNER_PID="''${PPID:-}" ${
            lib.getExe (mkResumeHook {
              inherit pkgs;
              name = "osc7577-resume-agy";
              idField = "conversationId";
              command = [
                "agy"
                "--resume"
              ];
              jsonOutput = true;
            })
          }'';
          timeout = 5;
        }
      ];
    };
}
