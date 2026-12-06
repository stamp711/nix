{
  flake.homeModules.cli-programs = {

    programs.codex = {
      enable = true;
      enableMcpIntegration = true;
      # Merge declared settings while allowing Codex to save runtime changes.
      mutableSettings = true;
      # Keep hooks.json Nix-owned so 3rd-party tools can't imperatively add hooks.
      hooks.SessionStart = [ ];
      settings = {
        approvals_reviewer = "auto_review";
        features.daemon_auto_start = false;
      };
    };

  };
}
