# We don't use a container because host kernel 7.x has <mod>.extra BTF, which dae can't load.
{ lib, self, ... }:
{
  flake.nixosModules.nuc =
    { config, ... }:
    let
      private = self.lib.mkAgeSecret config {
        rekeyFile = ./private.dae.age; # dae fragment: subscription, node, group
        owner = "microvm";
      };
      apiToken = "trusted-lan-no-auth";
      ipv4 = "10.0.10.12";
    in
    {
      age.secrets = private.ageSecret;

      services.traefik.dynamicConfigOptions.http = {
        routers.dae = {
          rule = "Host(`dae.nuc.apric.net`)";
          service = "dae";
          middlewares = [ "dae-token" ];
        };
        middlewares.dae-token.headers.customRequestHeaders.Authorization = "Bearer ${apiToken}";
        services.dae.loadBalancer.servers = [ { url = "http://${ipv4}:9527"; } ];
      };

      networking.networkmanager.unmanaged = [ "enp5s0" ];

      my.persistence.directories = [
        {
          directory = "${config.microvm.stateDir}/dae";
          user = "microvm";
          group = "kvm";
          mode = "0775";
        }
      ];

      microvm.vms.dae.config =
        { modulesPath, pkgs, ... }:
        {
          imports = [ "${modulesPath}/profiles/minimal.nix" ];
          system.stateVersion = "26.05";

          microvm = {
            credentialFiles.dae-private = private.path;
            vsock.cid = 3; # ssh root@vsock/3
            devices = [
              {
                bus = "pci";
                path = "0000:05:00.0"; # enp5s0
              }
            ];
            volumes = [
              {
                image = "persist.img";
                mountPoint = "/persist";
                size = 32;
              }
            ];
          };

          networking.usePredictableInterfaceNames = false; # eth0
          systemd.network.networks."10-eth0" = {
            matchConfig.Name = "eth0";
            address = [ "${ipv4}/24" ];
            gateway = [ "10.0.10.1" ];
            dns = [ "10.0.10.1" ];
          };
          networking.firewall.allowedTCPPorts = [ 9527 ]; # dae API

          services.udev.extraRules = ''
            ACTION=="add", SUBSYSTEM=="net", DRIVERS=="igc", RUN+="${pkgs.ethtool}/bin/ethtool --set-eee $name eee off"
          '';

          services.dae = {
            enable = true;
            assets = [ pkgs.v2ray-rules-dat ];
            package = pkgs.dae.overrideAttrs (old: {
              patches = (old.patches or [ ]) ++ [ ./group-chain.patch ];
              postBuild = (old.postBuild or "") + ''
                go test ./component/outbound ./component/outbound/dialer -run 'TestGroupChain|TestNeedsStickyIpCaching|TestRegistrationClosesEveryOwnedDialer'
              '';
            });
            config = ''
              include {
                private.dae
              }
              api {
                enabled: true
                listen: '0.0.0.0:9527'
                secret: '${apiToken}'
                allowed_hosts: 'dae.nuc.apric.net'
              }
            ''
            + lib.concatMapStrings builtins.readFile (
              builtins.filter (lib.hasSuffix ".dae") (lib.filesystem.listFilesRecursive ./config)
            );
          };
          systemd.services.dae = {
            serviceConfig.LoadCredential = [ "private.dae:dae-private" ];
            serviceConfig.Restart = "on-failure";
            startLimitIntervalSec = 0;
          };

          services.openssh = {
            enable = true;
            hostKeys = [
              {
                path = "/persist/ssh_host_ed25519_key";
                type = "ed25519";
              }
            ];
          };
          users.users.root.openssh.authorizedKeys.keys = self.lib.sshPubKeys;

          services.journald.settings.Journal.ForwardToConsole = true;
          console.enable = false;
        };
    };
}
