{
  inputs,
  lib,
  self,
  ...
}:
{
  flake.nixosModules.nuc =
    let
      nic = "enp4s0";
      vlan = 20;
      vlanIface = "${nic}.${toString vlan}";
      bridge = "br-services";
    in
    {

      networking = {
        vlans.${vlanIface} = {
          id = vlan;
          interface = nic;
        };
        bridges.${bridge}.interfaces = [ vlanIface ];
        networkmanager.unmanaged = [
          vlanIface
          bridge
        ];
      };

      my.reverse-tunnel.server = {
        enable = true;
        inherit bridge;
        sshPort = 58022; # NUC: 58022 -> VM:22
        publishers = [
          {
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGGfAr2tMhcrbtdxi2RjGCaXCTQGWB3dBlTEXN6/DUxE";
            allowedPorts = [ 58082 ];
          }
          {
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKGQExhqqGO/PPQqYHhyJDgn0x4wviM9K4mtQKOKzKu7";
          }
        ];
        consumers = self.lib.sshPubKeys;
      };

      microvm.vms.reverse-tunnel.config =
        { pkgs, ... }:
        {
          environment.systemPackages = [ inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex ];
          environment.sessionVariables.REX_AUTOSTART = "0";
          services.openssh = {
            enableRecommendedAlgorithms = true;
            settings.Macs = lib.mkOptionDefault (lib.mkAfter [ "hmac-sha2-256" ]);
          };
        };

    };
}
