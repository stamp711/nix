{ lib, self, ... }:
{
  flake.nixosModules.my =
    { config, utils, ... }:
    let
      cfg = config.my.reverse-tunnel.server;
      vmName = "reverse-tunnel";
      digest = builtins.hashString "sha256" "${config.networking.hostName}/${vmName}";
      macAddress =
        "02:" + lib.concatStringsSep ":" (lib.genList (i: builtins.substring (2 * i) 2 digest) 5);
    in
    {
      options.my.reverse-tunnel.server = {
        enable = lib.mkEnableOption "the reverse-tunnel microVM";

        bridge = lib.mkOption {
          type = lib.types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,14}";
          example = "br-services";
          description = "Existing host bridge that carries the VM's service network.";
        };

        publishers = lib.mkOption {
          default = [ ];
          description = "SSH keys and the VM ports each may publish.";
          type = lib.types.listOf (
            lib.types.submodule {
              options = {
                publicKey = lib.mkOption {
                  type = lib.types.singleLineStr;
                  description = "OpenSSH public key for this publisher.";
                };
                allowedPorts = lib.mkOption {
                  type = lib.types.nonEmptyListOf (lib.types.ints.between 1024 65535);
                  description = "Unprivileged TCP ports this key may publish on the VM.";
                };
              };
            }
          );
        };
      };

      config = lib.mkIf cfg.enable (
        let
          userName = "publisher";
          tap = "vm-reverse";
          inherit (cfg) publishers;
        in
        {
          microvm.host.enable = true;
          my.persistence.directories = [
            {
              directory = "${config.microvm.stateDir}/${vmName}";
              user = "microvm";
              group = "kvm";
              mode = "0775";
            }
          ];

          systemd.services."microvm-tap-interfaces@${vmName}" = {
            overrideStrategy = "asDropin";
            requires = [ "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${cfg.bridge}"}.device" ];
            after = [ "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${cfg.bridge}"}.device" ];
          };

          microvm.vms.${vmName}.config =
            { modulesPath, pkgs, ... }:
            {
              imports = [
                "${modulesPath}/profiles/minimal.nix"
                self.nixosModules.fail2ban
              ];
              system.stateVersion = "26.05";

              microvm = {
                interfaces = [
                  {
                    type = "tap";
                    id = tap;
                    mac = macAddress;
                  }
                ];
                binScripts.tap-up = lib.mkAfter ''
                  ${lib.getExe' pkgs.iproute2 "ip"} link set dev ${tap} master ${lib.escapeShellArg cfg.bridge}
                '';
                volumes = [
                  {
                    image = "persist.img";
                    mountPoint = "/persist";
                    size = 32;
                  }
                ];
              };

              networking = {
                useNetworkd = true;
                useDHCP = false;
                enableIPv6 = false;
                firewall.allowedTCPPorts = lib.concatMap (publisher: publisher.allowedPorts) publishers;
                nftables.enable = true;
                # A published service may answer, but the VM starts no other connections.
                nftables.tables.egress = {
                  family = "inet";
                  content = ''
                    chain output {
                      type filter hook output priority filter; policy drop;
                      oifname "lo" accept
                      ct state established,related accept
                      udp sport 68 udp dport 67 accept
                    }
                  '';
                };
              };
              systemd.network.networks."10-service" = {
                matchConfig.MACAddress = macAddress;
                networkConfig = {
                  DHCP = "ipv4";
                  LinkLocalAddressing = "no";
                };
                dhcpV4Config.ClientIdentifier = "mac";
              };

              services.openssh = {
                enable = true;
                hostKeys = [
                  {
                    path = "/persist/ssh_host_ed25519_key";
                    type = "ed25519";
                  }
                ];
                settings = {
                  PasswordAuthentication = false;
                  KbdInteractiveAuthentication = false;
                  PermitRootLogin = "no";
                  AllowUsers = [ userName ];
                  AllowTcpForwarding = "remote";
                  AllowStreamLocalForwarding = false;
                  GatewayPorts = "clientspecified";
                  ClientAliveInterval = 30;
                  MaxSessions = 0; # Forwarding only; no shell, exec, or subsystem sessions.
                };
              };
              users.users.${userName} = {
                isSystemUser = true;
                group = userName;
                openssh.authorizedKeys.keys = map (
                  publisher:
                  lib.concatStringsSep "," (
                    [
                      "restrict"
                      "port-forwarding"
                    ]
                    ++ map (port: ''permitlisten="0.0.0.0:${toString port}"'') publisher.allowedPorts
                  )
                  + " "
                  + publisher.publicKey
                ) publishers;
              };
              users.groups.${userName} = { };

              services.timesyncd.enable = false;
              console.enable = false;
              powerManagement.enable = false;
              nix.enable = false;

              # Guest logs surface in journalctl -u microvm@reverse-tunnel.
              services.journald.settings.Journal.ForwardToConsole = true;

              security.protectKernelImage = true; # no kexec
              boot.kernel.sysctl."kernel.kptr_restrict" = 2;
              boot.kernel.sysctl."kernel.dmesg_restrict" = 1;
            };
        }
      );
    };
}
