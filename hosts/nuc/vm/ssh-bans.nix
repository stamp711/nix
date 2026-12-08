{ self, ... }:
{
  flake.nixosModules.nuc =
    let
      bans = {
        imports = [ self.nixosModules.ssh-bans ];
        my.ssh-bans.enable = true;
      };
    in
    {
      microvm.vms.ariadne.config = bans;
      microvm.vms.charon.config = bans;
    };
}
