{
  flake.nixosModules.nuc =
    { pkgs, ... }:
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

      # NUC: 58022 -> VM:22
      systemd.sockets.reverse-tunnel-ssh = {
        wantedBy = [ "sockets.target" ];
        listenStreams = [ "0.0.0.0:58022" ];
      };
      systemd.services.reverse-tunnel-ssh.serviceConfig = {
        ExecStart = "${pkgs.systemd}/lib/systemd/systemd-socket-proxyd 10.0.20.155:22";
        DynamicUser = true;
      };

    };
}
