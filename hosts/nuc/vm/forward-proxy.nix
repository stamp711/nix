{ self, ... }:
{
  flake.nixosModules.nuc.my.forward-proxy.server = {
    enable = true;
    authorizedKeys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGGfAr2tMhcrbtdxi2RjGCaXCTQGWB3dBlTEXN6/DUxE" # dev
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKGQExhqqGO/PPQqYHhyJDgn0x4wviM9K4mtQKOKzKu7" # Q1
    ];
    allowedDomains = self.lib.gatedDomains;

    # Surge relays through Snell on "via".
    upstream = {
      address = "10.0.10.10";
      port = 6150;
    };
  };
}
