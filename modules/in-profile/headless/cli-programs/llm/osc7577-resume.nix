# Report agent sessions via OSC 7577 so terminals (Rex, Herdr, ...) can resume them after a restart.
# Pi (>= 1.7.0) and omp emit OSC 7577 natively and need no hook here.
# TODO: drop each agent entry once that CLI emits OSC 7577 natively.
{ lib, ... }:
let
  mkResumeHook =
    {
      pkgs,
      name,
      jqFilter ? ".session_id // empty",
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
          id=$(jq -r ${lib.escapeShellArg jqFilter} || true)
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
        events = [
          "SessionStart"
          "UserPromptSubmit"
        ];
        timeout = 5;
        # Codex execs managed hooks directly, so $PPID is already Codex's PID.
        command = lib.getExe (mkResumeHook {
          inherit pkgs;
          name = "osc7577-resume-codex";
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
      programs.claude-code.settings.hooks =
        let
          # Claude runs hooks via `sh -c`, so capture its PID before entering the script.
          hook = {
            type = "command";
            command = ''OSC7577_OWNER_PID="''${PPID:-}" ${
              lib.getExe (mkResumeHook {
                inherit pkgs;
                name = "osc7577-resume-claude";
                command = [
                  "claude"
                  "--resume"
                ];
              })
            }'';
            timeout = 5;
          };
        in
        {
          SessionStart = [ { hooks = [ hook ]; } ];
          UserPromptSubmit = [ { hooks = [ hook ]; } ];
        };

      my.antigravity.hooks.osc7577-resume =
        let
          # agy runs hooks via `sh -c`; skip subagents (non-empty parentConversationId) and mid-turn tool-loop invocations.
          hook = {
            type = "command";
            command = ''OSC7577_OWNER_PID="''${PPID:-}" ${
              lib.getExe (mkResumeHook {
                inherit pkgs;
                name = "osc7577-resume-agy";
                jqFilter = ''select((.parentConversationId // "") == "" and (.invocationNum // 0) == 0) | .conversationId // empty'';
                command = [
                  "agy"
                  "--resume"
                ];
                jsonOutput = true;
              })
            }'';
            timeout = 5;
          };
        in
        {
          SessionStart = [ hook ];
          PreInvocation = [ hook ];
        };
    };
}
