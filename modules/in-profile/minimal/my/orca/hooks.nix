{ lib, self, ... }:
let
  codexHookModule =
    { config, pkgs, ... }:
    lib.mkIf (config.home-manager.users.${config.my.primaryUser}.my.orca.enable or false) {
      my.codex.managedHooks =
        let
          codexHook = pkgs.writeShellScript "orca-codex-hook" ''
            : orca-agent-hook-form=2
            if [ -n "''${ORCA_PANE_KEY-}" ] && [ -n "''${ORCA_AGENT_HOOK_ROOT-}" ] && [ -f "''${ORCA_AGENT_HOOK_ROOT-}/agent-hooks/codex-hook.sh" ]; then
              /bin/sh "''${ORCA_AGENT_HOOK_ROOT-}/agent-hooks/codex-hook.sh" || :
            elif [ -z "''${ORCA_AGENT_HOOK_ROOT-}" ] && [ -n "''${ORCA_PANE_KEY-}" ] && [ -n "''${ORCA_AGENT_HOOK_PORT-}" ] && [ -f "''${HOME-}/.orca/agent-hooks/codex-hook.sh" ]; then
              /bin/sh "''${HOME-}/.orca/agent-hooks/codex-hook.sh" || :
            else
              cat >/dev/null 2>&1 || :
            fi
          '';
        in
        {
          orca-status = {
            events = [
              "SessionStart"
              "UserPromptSubmit"
              "PreToolUse"
              "PermissionRequest"
              "PostToolUse"
              "SubagentStart"
              "SubagentStop"
              "Stop"
            ];
            timeout = 10;
            statusMessage = "Reporting status to Orca";
            command = codexHook;
          };
          orca-status-interrupt = {
            events = [ "Interrupt" ];
            timeout = 3;
            statusMessage = "Reporting status to Orca";
            command = codexHook;
          };
        };
    };
in
{
  flake.nixosModules.my = codexHookModule;
  flake.darwinModules.my = codexHookModule;

  flake.homeModules.my =
    { config, pkgs, ... }:
    lib.mkIf config.my.orca.enable {
      programs.claude-code.settings.hooks =
        let
          claudeHook = pkgs.writeShellScript "orca-claude-hook" ''
            if [ -n "''${ORCA_PANE_KEY-}''${ORCA_AGENT_PANE-}" ] && [ -x "''${HOME-}/.orca/agent-hooks/claude-hook.sh" ]; then
              exec /bin/sh "''${HOME-}/.orca/agent-hooks/claude-hook.sh"
            else
              cat >/dev/null 2>&1 || :
              printf '{}\n'
            fi
          '';

          mkClaudeHook =
            {
              matcher ? null,
              timeout ? 10,
            }:
            [
              (self.lib.mergeDisjoint [
                (lib.optionalAttrs (matcher != null) { inherit matcher; })
                {
                  hooks = [
                    {
                      type = "command";
                      command = ''ORCA_HOOK_AGENT_PID="''${PPID:-}" ${claudeHook}'';
                      inherit timeout;
                    }
                  ];
                }
              ])
            ];
        in
        {
          Elicitation = mkClaudeHook { matcher = "*"; };
          ElicitationResult = mkClaudeHook { matcher = "*"; };
          PermissionRequest = mkClaudeHook {
            matcher = "*";
            timeout = 130;
          };
          PostCompact = mkClaudeHook { };
          PostToolBatch = mkClaudeHook { };
          PostToolUse = mkClaudeHook { matcher = "*"; };
          PostToolUseFailure = mkClaudeHook { matcher = "*"; };
          PreToolUse = mkClaudeHook {
            matcher = "*";
            timeout = 30;
          };
          SessionEnd = mkClaudeHook { };
          SessionStart = mkClaudeHook { };
          Stop = mkClaudeHook { };
          StopFailure = mkClaudeHook { };
          SubagentStart = mkClaudeHook { };
          SubagentStop = mkClaudeHook { };
          TeammateIdle = mkClaudeHook { };
          UserPromptSubmit = mkClaudeHook { };
        };

      my.antigravity.hooks.orca-status =
        let
          agyHook = pkgs.writeShellScript "orca-antigravity-hook" ''
            if [ -n "''${ORCA_PANE_KEY-}''${ORCA_AGENT_PANE-}" ] && [ -x "''${HOME-}/.orca/agent-hooks/antigravity-hook.sh" ]; then
              exec /bin/sh "''${HOME-}/.orca/agent-hooks/antigravity-hook.sh"
            else
              case "''${ORCA_ANTIGRAVITY_EVENT-}" in
                Stop) printf '{"decision":""}\n' ;;
                PreToolUse) ;;
                *) printf '{}\n' ;;
              esac
              { exec 3<&0; { cat <&3 || :; } >/dev/null 2>&1 & }
            fi
          '';

          mkAgyHandler = event: {
            type = "command";
            command = ''ORCA_HOOK_AGENT_PID="''${PPID:-}" ORCA_ANTIGRAVITY_EVENT=${event} ${agyHook}'';
            timeout = 10;
          };
        in
        {
          PreInvocation = [ (mkAgyHandler "PreInvocation") ];
          PostInvocation = [ (mkAgyHandler "PostInvocation") ];
          Stop = [ (mkAgyHandler "Stop") ];
          PreToolUse = [
            {
              matcher = "*";
              hooks = [ (mkAgyHandler "PreToolUse") ];
            }
          ];
          PostToolUse = [
            {
              matcher = "*";
              hooks = [ (mkAgyHandler "PostToolUse") ];
            }
          ];
        };
    };
}
