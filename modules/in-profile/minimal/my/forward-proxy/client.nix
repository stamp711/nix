{ lib, ... }:
{
  flake.homeModules.my =
    { config, pkgs, ... }:
    let
      cfg = config.my.forward-proxy.client;
      inherit (import ./ports.nix) sshPort proxyPort;
      sshArgs = [
        "${lib.getExe' pkgs.openssh "ssh"}"
        "-N"
        "-S"
        "none"
        "-oBatchMode=yes"
        "-oStrictHostKeyChecking=accept-new"
        "-oExitOnForwardFailure=yes"
        "-oServerAliveInterval=15"
        "-oServerAliveCountMax=3"
      ]
      ++ lib.optionals (cfg.identityFile != null) [
        "-F"
        "none"
        "-i"
        cfg.identityFile
        "-oIdentitiesOnly=yes"
      ]
      ++ [
        "-p"
        (toString cfg.sshPort)
        "-L"
        "127.0.0.1:${toString cfg.localPort}:127.0.0.1:${toString proxyPort}"
        "proxy@${cfg.host}"
      ];
      sshTunnel = pkgs.writeShellScript "forward-proxy-client" ''
        exec ${lib.escapeShellArgs sshArgs}
      '';
    in
    {
      options.my.forward-proxy.client = {
        enable = lib.mkEnableOption "the SSH tunnel to the forward proxy";

        host = lib.mkOption {
          type = lib.types.strMatching "[a-zA-Z0-9:][a-zA-Z0-9.:-]*";
          description = "Hostname or IP address of the forward-proxy host.";
        };

        sshPort = lib.mkOption {
          type = lib.types.port;
          default = sshPort;
          description = "TCP port of the SSH endpoint the client connects to.";
        };

        identityFile = lib.mkOption {
          type = lib.types.nullOr lib.types.str;
          default = "${config.home.homeDirectory}/.ssh/id_ed25519";
          defaultText = lib.literalExpression ''"''${config.home.homeDirectory}/.ssh/id_ed25519"'';
          description = "Absolute path to the client SSH identity file. Set to null to use the normal OpenSSH configuration and identity selection.";
        };

        localPort = lib.mkOption {
          type = lib.types.port;
          default = 6150;
          description = "Loopback TCP port for the local HTTP proxy.";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = cfg.sshPort != 0;
            message = "my.forward-proxy.client.sshPort must be nonzero.";
          }
          {
            assertion = cfg.localPort != 0;
            message = "my.forward-proxy.client.localPort must be nonzero for SSH local forwarding.";
          }
        ];

        systemd.user.services.forward-proxy = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          Unit = {
            Description = "Forward proxy SSH tunnel";
            StartLimitIntervalSec = 0;
          };
          Service = {
            ExecStart = toString sshTunnel;
            Restart = "always";
            RestartSec = 10;
          };
          Install.WantedBy = [ "default.target" ];
        };

        launchd.agents.forward-proxy = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin {
          enable = true;
          config = {
            ProgramArguments = sshArgs;
            RunAtLoad = true;
            KeepAlive = true;
            ThrottleInterval = 10;
          };
        };
      };
    };
}
