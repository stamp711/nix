{
  flake.nixosModules.nuc =
    let
      nic = "enp4s0";
      vlan = 20;
      vlanIface = "${nic}.${toString vlan}";
      bridge = "br-services";
    in
    {

      my.reverse-tunnel.server = {
        enable = true;
        inherit bridge;
        sshPort = 58022; # NUC: 58022 -> VM:22
        publishers = [
          {
            publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGGfAr2tMhcrbtdxi2RjGCaXCTQGWB3dBlTEXN6/DUxE";
            allowedPorts = [ 58082 ];
          }
        ];
      };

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

    };
}
