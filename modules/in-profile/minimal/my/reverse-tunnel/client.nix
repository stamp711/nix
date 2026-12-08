{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    let
      cfg = config.my.reverse-tunnel.client;
      forwards = map (
        entry:
        if builtins.isInt entry then
          {
            local = entry;
            remote = entry;
          }
        else
          entry
      ) cfg.publish;
    in
    {
      options.my.reverse-tunnel.client = {
        host = lib.mkOption {
          type = lib.types.strMatching "[a-zA-Z0-9:][a-zA-Z0-9.:-]*";
          example = "reverse-tunnel.lan";
          description = "Hostname or IP address of the reverse-tunnel VM.";
        };

        identityFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = "${config.home.homeDirectory}/.ssh/id_ed25519";
          defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/.ssh/id_ed25519"'';
          description = "Absolute path to the SSH identity file. Set to null to use the normal OpenSSH configuration and identity selection.";
        };

        publish = lib.mkOption {
          type = lib.types.listOf (
            lib.types.either lib.types.port (
              lib.types.submodule {
                options = {
                  local = lib.mkOption {
                    type = lib.types.port;
                    description = "TCP port on the publisher's loopback interface.";
                  };
                  remote = lib.mkOption {
                    type = lib.types.port;
                    description = "TCP port on the reverse-tunnel VM.";
                  };
                };
              }
            )
          );
          default = [ ];
          example = lib.literalExpression "[ 3000 { local = 8080; remote = 58083; } ]";
          description = "Local TCP ports to publish. A bare port uses the same VM port; an empty list starts no tunnels.";
        };
      };

      config = lib.mkIf (forwards != [ ]) (
        let
          sshArgs =
            forward:
            [
              "${lib.getExe' pkgs.openssh "ssh"}"
              "-N"
              "-oBatchMode=yes"
              "-oStrictHostKeyChecking=accept-new"
              "-oExitOnForwardFailure=yes"
              "-oServerAliveInterval=15"
            ]
            ++ lib.optionals (cfg.identityFile != null) [
              "-F"
              "none"
              "-i"
              cfg.identityFile
              "-oIdentitiesOnly=yes"
            ]
            ++ [
              "-R"
              "0.0.0.0:${toString forward.remote}:127.0.0.1:${toString forward.local}"
              "publisher@${cfg.host}"
            ];

          # One user service per forward, so a refused listener keeps the others running.
          mapForwards =
            make:
            lib.listToAttrs (
              map (forward: lib.nameValuePair "reverse-tunnel-${toString forward.remote}" (make forward)) forwards
            );
        in
        {
          systemd.user.services = lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
            mapForwards (
              forward:
              let
                tunnel = pkgs.writeShellScript "reverse-tunnel-${toString forward.remote}" ''
                  exec ${lib.escapeShellArgs (sshArgs forward)}
                '';
              in
              {
                Unit.Description = "Publish TCP port ${toString forward.local} as ${toString forward.remote}";
                Service = {
                  ExecStart = toString tunnel;
                  Restart = "always";
                  RestartSec = 10;
                };
                Install.WantedBy = [ "default.target" ];
              }
            )
          );

          launchd.agents = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin (
            mapForwards (forward: {
              enable = true;
              config = {
                ProgramArguments = sshArgs forward;
                KeepAlive = true;
              };
            })
          );
        }
      );
    };
}
