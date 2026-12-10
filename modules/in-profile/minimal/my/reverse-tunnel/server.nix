{ lib, self, ... }:
{
  flake.nixosModules.my =
    {
      config,
      pkgs,
      utils,
      ...
    }:
    let
      cfg = config.my.reverse-tunnel.server;
      vmName = "reverse-tunnel";
    in
    {
      options.my.reverse-tunnel.server = {
        enable = lib.mkEnableOption "the reverse-tunnel microVM";

        bridge = lib.mkOption {
          type = lib.types.strMatching "[a-zA-Z0-9_][a-zA-Z0-9_.-]{0,14}";
          example = "br-services";
          description = "Host bridge for published services.";
        };

        sshPort = lib.mkOption {
          type = lib.types.ints.between 1 65535;
          example = 58022;
          description = "Host TCP port forwarded to the VM's SSH server.";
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
                  type = lib.types.listOf (lib.types.ints.between 1024 65535);
                  default = [ ];
                  description = "Unprivileged TCP ports this key may publish on the VM. Empty allows Unix sockets only.";
                };
              };
            }
          );
        };

        consumers = lib.mkOption {
          type = lib.types.listOf lib.types.singleLineStr;
          default = [ ];
          description = "SSH public keys allowed to access the VM as `consumer` for local forwarding and consuming published Unix sockets.";
        };
      };

      config = lib.mkIf cfg.enable (
        let
          passtRuntimeDir = "passt/${vmName}";
          passtSocket = "/run/${passtRuntimeDir}/passt.sock";
          sshAddress = "10.0.2.15";

          nftVmName = lib.replaceStrings [ "-" ] [ "_" ] vmName;
          nftTable = "${nftVmName}_egress";
          nftSet = "passt_${nftVmName}";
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

          # Host SSH ingress.
          systemd.services."passt-${vmName}" = {
            description = "Publisher SSH for the ${vmName} VM";
            requiredBy = [ "microvm@${vmName}.service" ];
            before = [ "microvm@${vmName}.service" ];
            requires = [ "nftables.service" ];
            wants = [ "network-online.target" ];
            after = [
              "nftables.service"
              "network-online.target"
            ];
            serviceConfig = {
              User = "microvm";
              RuntimeDirectory = passtRuntimeDir;
              NFTSet = "cgroup:inet:${nftTable}:${nftSet}";
              ExecStart = lib.concatStringsSep " " [
                "${pkgs.passt}/bin/passt"
                "--foreground"
                "--quiet"
                "--socket ${passtSocket}"
                "--ipv4-only"
                "--address ${sshAddress}/24"
                "--gateway 10.0.2.2"
                "--tcp-ports ${toString cfg.sshPort}:22"
                "--no-map-gw"
                "--no-dhcp-dns"
                "--no-udp"
                "--no-icmp"
              ];
              Restart = "on-failure";
            };
          };

          # Host backstop: passt can reply to connections but cannot open new ones.
          networking.nftables = {
            enable = true;
            checkRuleset = false; # The build sandbox lacks cgroup socket matching.
            tables.${nftTable} = {
              family = "inet";
              content = ''
                set ${nftSet} {
                  type cgroupsv2
                }
                chain output {
                  type filter hook output priority filter; policy accept;
                  socket cgroupv2 level 2 @${nftSet} jump restrict_egress
                }
                chain restrict_egress {
                  ct state established,related accept
                  counter drop
                }
              '';
            };
          };

          # Host bridge dependency for the service NIC.
          systemd.services."microvm-tap-interfaces@${vmName}" = rec {
            requires = [ "${utils.escapeSystemdPath "/sys/subsystem/net/devices/${cfg.bridge}"}.device" ];
            after = requires;
          };

          microvm.vms.${vmName}.config =
            { modulesPath, pkgs, ... }:
            let
              tap = "vm-reverse";
              digest = builtins.hashString "sha256" "${config.networking.hostName}/${vmName}";
              macSuffix = lib.concatStringsSep ":" (lib.genList (i: builtins.substring (2 * i) 2 digest) 5);
              sshMac = "06:${macSuffix}";
              serviceMac = "02:${macSuffix}";
            in
            {
              imports = [
                "${modulesPath}/profiles/minimal.nix"
                self.nixosModules.fail2ban
              ];
              system.stateVersion = "26.05";

              microvm.volumes = [
                {
                  image = "persist.img";
                  mountPoint = "/persist";
                  size = 32;
                }
              ];

              # Publisher SSH (passt).
              microvm.qemu.extraArgs = [
                "-netdev"
                "stream,id=ssh,addr.type=unix,addr.path=${passtSocket},reconnect-ms=1000"
                "-device"
                "virtio-net-device,netdev=ssh,mac=${sshMac}"
              ];
              systemd.network.networks."10-publisher-ssh" = rec {
                matchConfig.MACAddress = sshMac;
                networkConfig.DHCP = "ipv4";
                dhcpV4Config.RouteTable = 100;
                # Keep publisher SSH replies off the bridge's default route.
                routingPolicyRules = [
                  {
                    From = "${sshAddress}/32";
                    Table = dhcpV4Config.RouteTable;
                    Priority = 100;
                  }
                ];
              };

              # Bridged TAP for published ports.
              microvm.interfaces = [
                {
                  type = "tap";
                  id = tap;
                  mac = serviceMac;
                }
              ];
              microvm.binScripts.tap-up = lib.mkAfter ''
                ${lib.getExe' pkgs.iproute2 "ip"} link set dev ${tap} master ${lib.escapeShellArg cfg.bridge}
              '';

              networking.firewall.allowedTCPPorts = lib.concatMap (
                publisher: publisher.allowedPorts
              ) cfg.publishers;

              # Guest egress: replies, loopback, and DHCPv4 only.
              networking.nftables = {
                enable = true;
                tables.egress = {
                  family = "inet";
                  content = ''
                    chain output {
                      type filter hook output priority filter; policy drop;
                      oifname "lo" accept
                      ct state established,related accept
                      udp sport 68 udp dport 67 accept # DHCPv4
                    }
                  '';
                };
              };

              # Shared via publisher group to consumer
              systemd.tmpfiles.rules = [ "d /run/reverse-tunnel 0750 publisher publisher -" ];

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
                  AllowUsers = [
                    "publisher"
                    "consumer"
                  ];
                  AllowTcpForwarding = "remote";
                  AllowStreamLocalForwarding = "remote";
                  StreamLocalBindUnlink = true;
                  StreamLocalBindMask = "0117";
                  GatewayPorts = "clientspecified";
                  ClientAliveInterval = 30;
                  MaxSessions = 0; # Forwarding only; no shell, exec, or subsystem sessions.
                };
                extraConfig = ''
                  Match User consumer
                    AllowTcpForwarding local
                    AllowStreamLocalForwarding local
                    MaxSessions 10
                '';
              };

              users.users.consumer = {
                isSystemUser = true;
                group = "publisher";
                shell = pkgs.runtimeShell;
                openssh.authorizedKeys.keys = cfg.consumers;
              };

              users.users.publisher = {
                isSystemUser = true;
                group = "publisher";
                openssh.authorizedKeys.keys = map (
                  publisher:
                  let
                    # OpenSSH gates StreamLocal on AllowTcpForwarding, so socket-only keys block TCP via a privileged port.
                    permitListen = lib.concatMapStringsSep "," (listen: ''permitlisten="${listen}"'') (
                      if publisher.allowedPorts == [ ] then
                        [ "127.0.0.1:1" ]
                      else
                        map (port: "0.0.0.0:${toString port}") publisher.allowedPorts
                    );
                  in
                  "restrict,port-forwarding,${permitListen} ${publisher.publicKey}"
                ) cfg.publishers;
              };
              users.groups.publisher = { };

              services.timesyncd.enable = false;
              console.enable = false;
              powerManagement.enable = false;
              nix.enable = false;

              # Forward guest logs to the host's MicroVM journal.
              services.journald.settings.Journal.ForwardToConsole = true;

              security.protectKernelImage = true; # no kexec
              boot.kernel.sysctl."kernel.kptr_restrict" = 2;
              boot.kernel.sysctl."kernel.dmesg_restrict" = 1;
            };
        }
      );
    };
}
