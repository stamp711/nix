{
  lib,
  self,
  ...
}:
{
  flake.nixosModules.my =
    { config, pkgs, ... }:
    let
      cfg = config.my.forward-proxy.server;
      userName = "proxy";
      proxyKeys = cfg.authorizedKeys;

      inherit (import ./ports.nix) sshPort proxyPort;

      inherit (cfg) upstream;
      upstreamRule = "ip daddr ${upstream.address} tcp dport ${toString upstream.port} accept";

      passtRuntimeDir = "passt/forward-proxy"; # relative: systemd RuntimeDirectory= rejects absolute
      passtSocket = "/run/${passtRuntimeDir}/passt.sock";

      inherit (cfg) allowedDomains;
    in
    {
      options.my.forward-proxy.server = {
        enable = lib.mkEnableOption "the SSH-accessible forward-proxy microVM";

        sshPort = lib.mkOption {
          type = lib.types.port;
          default = sshPort;
          readOnly = true;
          description = "TCP port on the host for SSH access to the proxy VM.";
        };

        authorizedKeys = lib.mkOption {
          type = lib.types.nonEmptyListOf lib.types.singleLineStr;
          description = "SSH public keys allowed to connect as the proxy user.";
        };

        allowedDomains = lib.mkOption {
          type = lib.types.nonEmptyListOf (lib.types.strMatching "[a-zA-Z0-9-]+(\\.[a-zA-Z0-9-]+)+");
          description = "Domain suffixes allowed through the proxy, including each named domain itself.";
        };

        upstream.address = lib.mkOption {
          type =
            let
              octet = "(25[0-5]|2[0-4][0-9]|1[0-9][0-9]|[1-9]?[0-9])";
            in
            lib.types.strMatching "${octet}(\\.${octet}){3}";
          description = "IPv4 address of the upstream HTTP proxy.";
        };

        upstream.port = lib.mkOption {
          type = lib.types.ints.between 1 65535;
          description = "TCP port of the upstream HTTP proxy.";
        };
      };

      config = lib.mkIf cfg.enable {
        microvm.host.enable = true;

        my.persistence.directories = [
          {
            directory = "${config.microvm.stateDir}/forward-proxy";
            user = "microvm";
            group = "kvm";
            mode = "0775";
          }
        ];

        systemd.services.passt-forward-proxy = {
          description = "passt networking for the forward-proxy microVM";
          before = [ "microvm@forward-proxy.service" ];
          requiredBy = [ "microvm@forward-proxy.service" ];
          after = [ "nftables.service" ]; # egress-guard set must exist before NFTSet
          serviceConfig = {
            User = "microvm";
            RuntimeDirectory = passtRuntimeDir;
            NFTSet = "cgroup:inet:forward_proxy_egress:forward_proxy";
            ExecStart = lib.concatStringsSep " " [
              "${pkgs.passt}/bin/passt"
              "--foreground"
              "--quiet"
              "--socket ${passtSocket}"
              "--address 10.0.2.15"
              "--netmask 24"
              "--gateway 10.0.2.2"
              "--tcp-ports ${toString sshPort}:22"
              "--no-map-gw" # no route to the host
              "--no-dhcp-dns"
              "--no-udp"
              "--no-icmp" # implies --no-ndp
              "--no-dhcpv6"
              "--no-ra"
            ];
            Restart = "on-failure";
          };
        };

        # Host backstop: only allow VM replies and access to the upstream proxy.
        networking.nftables.enable = true;
        networking.nftables.checkRuleset = false; # The build sandbox lacks cgroup socket matching.
        networking.nftables.tables.forward_proxy_egress = {
          family = "inet";
          content = ''
            set forward_proxy {
              type cgroupsv2
            }
            chain output {
              type filter hook output priority filter; policy accept;
              socket cgroupv2 level 2 @forward_proxy jump restrict_egress
            }
            chain restrict_egress {
              ct state established,related accept
              ${upstreamRule}
              counter drop
            }
          '';
        };

        microvm.vms.forward-proxy.config =
          { modulesPath, pkgs, ... }:
          let
            # Match each allowed domain and its subdomains.
            filterFile = pkgs.writeText "forward-proxy-allow" (
              lib.concatMapStringsSep "\n" (
                d: "(^|\\.)" + lib.replaceStrings [ "." ] [ "\\." ] d + "$"
              ) allowedDomains
              + "\n"
            );
          in
          {
            # nixpkgs minimal, without the host profile.
            imports = [
              "${modulesPath}/profiles/minimal.nix"
              self.nixosModules.ssh-bans
            ];
            my.ssh-bans.enable = true;
            system.stateVersion = "26.05";

            microvm = {
              qemu.extraArgs = [
                "-netdev"
                # reconnect-ms: tolerate passt (re)starts and startup ordering
                "stream,id=net0,addr.type=unix,addr.path=${passtSocket},reconnect-ms=1000"
                "-device"
                "virtio-net-device,netdev=net0"
              ];
              volumes = [
                {
                  image = "persist.img";
                  mountPoint = "/persist";
                  size = 32;
                }
              ];
            };

            # Egress locked to the upstream (tinyproxy never resolves origins).
            networking.nftables.enable = true;
            networking.nftables.tables.egress = {
              family = "inet";
              content = ''
                chain output {
                  type filter hook output priority filter; policy drop;
                  ct state established,related accept
                  oifname "lo" accept
                  ${upstreamRule}
                }
              '';
            };

            # SSH keys can forward only to the loopback proxy.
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
                AllowTcpForwarding = "local";
                ClientAliveInterval = 30;
                ClientAliveCountMax = 3;
                MaxSessions = 0; # forwarding only, no shell/exec sessions
                LoginGraceTime = 20;
                MaxStartups = "3:50:10";
              };
            };
            users.users.${userName} = {
              isSystemUser = true;
              group = userName;
              shell = "${pkgs.shadow}/bin/nologin";
              openssh.authorizedKeys.keys = map (
                k: ''restrict,permitopen="127.0.0.1:${toString proxyPort}",port-forwarding ${k}''
              ) proxyKeys;
            };
            users.groups.${userName} = { };

            # Only allowlisted domains are forwarded to the upstream.
            services.tinyproxy = {
              enable = true;
              settings = {
                Listen = "127.0.0.1";
                Port = proxyPort;
                Allow = "127.0.0.1";
                FilterDefaultDeny = "Yes";
                FilterExtended = "Yes";
                Filter = "${filterFile}";
                Upstream = "http ${upstream.address}:${toString upstream.port}";
                DisableViaHeader = "Yes";
              };
            };

            services.timesyncd.enable = false;
            console.enable = false;
            powerManagement.enable = false;
            nix.enable = false;

            # Guest logs surface in journalctl -u microvm@forward-proxy.
            services.journald.settings.Journal.ForwardToConsole = true;

            security.protectKernelImage = true; # no kexec
            boot.kernel.sysctl."kernel.kptr_restrict" = 2;
            boot.kernel.sysctl."kernel.dmesg_restrict" = 1;
          };
      };
    };
}
