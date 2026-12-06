{ lib, self, ... }:
let
  # Managed hooks don't need TUI trust.
  codexManagedHooksModule =
    { config, pkgs, ... }:
    let
      cfg = config.my.codex.managedHooks;
    in
    {
      options.my.codex.managedHooks = lib.mkOption {
        default = { };
        description = "Hooks codex runs unconditionally, named by their file under {file}`/etc/codex/hooks`.";
        type = lib.types.attrsOf (
          lib.types.submodule {
            options = {
              events = lib.mkOption {
                type = lib.types.listOf (
                  lib.types.enum [
                    "PreToolUse"
                    "PostToolUse"
                    "PermissionRequest"
                    "PreCompact"
                    "PostCompact"
                    "SessionStart"
                    "SessionEnd"
                    "SubagentStart"
                    "SubagentStop"
                    "Stop"
                    "Interrupt"
                    "UserPromptSubmit"
                  ]
                );
                description = "Codex hook events to fire on.";
              };
              matcher = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Optional regex over codex tool names; file edits are `apply_patch`.";
              };
              command = lib.mkOption {
                type = lib.types.path;
                description = "Executable receiving the hook payload on stdin.";
              };
              timeout = lib.mkOption {
                type = lib.types.nullOr lib.types.ints.positive;
                default = null;
                description = "Optional hook timeout in seconds.";
              };
              statusMessage = lib.mkOption {
                type = lib.types.nullOr lib.types.str;
                default = null;
                description = "Optional status text shown while the hook runs.";
              };
            };
          }
        );
      };

      config = lib.mkIf (cfg != { }) (
        let
          # codex only runs commands living under managed_dir
          managedDir = "/etc/codex/hooks";
          # The hooks grouped by event, the shape requirements.toml wants.
          byEvent = lib.zipAttrs (
            lib.mapAttrsToList (
              name: hook:
              lib.genAttrs hook.events (
                _:
                self.lib.mergeDisjoint [
                  (lib.optionalAttrs (hook.matcher != null) { inherit (hook) matcher; })
                  {
                    hooks = [
                      (self.lib.mergeDisjoint [
                        {
                          type = "command";
                          command = "${managedDir}/${name}";
                        }
                        (lib.optionalAttrs (hook.timeout != null) { inherit (hook) timeout; })
                        (lib.optionalAttrs (hook.statusMessage != null) { inherit (hook) statusMessage; })
                      ])
                    ];
                  }
                ]
              )
            ) cfg
          );
        in
        {
          environment.etc = self.lib.mergeDisjoint [
            {
              "codex/requirements.toml".source = (pkgs.formats.toml { }).generate "codex-requirements" {
                features.hooks = true;
                hooks = lib.attrsets.unionOfDisjoint { managed_dir = managedDir; } byEvent;
              };
            }
            (lib.mapAttrs' (name: hook: lib.nameValuePair "codex/hooks/${name}" { source = hook.command; }) cfg)
          ];
        }
      );
    };
in
{
  flake.nixosModules.my = codexManagedHooksModule;
  flake.darwinModules.my = codexManagedHooksModule;
}
