{ lib, ... }:
{
  flake.homeModules.core =
    { config, pkgs, ... }:
    {
      # Default secretsDir is a shell expression, override with a literal path instead.
      # It's only a symlink, the actual secrets are still in an ephemeral runtime dir.
      age.secretsDir = "${config.xdg.dataHome}/agenix";

      # Decrypt user secrets before basic.target so normal user services start after them.
      systemd.user.services.agenix = lib.mkIf (pkgs.stdenv.hostPlatform.isLinux && config.age.enable) {
        Unit = {
          DefaultDependencies = false;
          Before = [
            "basic.target"
            "shutdown.target"
          ];
          Conflicts = [ "shutdown.target" ];
        };
        Service.TimeoutStartSec = "30s";
        Install.WantedBy = lib.mkForce [ "basic.target" ];
      };

      # Upstream also sets `Crashed = false`, which restarts the agent after every clean exit.
      launchd.agents.activate-agenix.config.KeepAlive = lib.mkForce { SuccessfulExit = false; };
    };
}
