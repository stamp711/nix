# Surface Pro 11 for Business (Intel, Lunar Lake)
{ inputs, ... }:
{
  flake.nixosModules.surface =
    { config, lib, ... }:
    {
      boot.extraModulePackages = [
        (config.boot.kernelPackages.callPackage ./soundwire-intel.nix { })
        (config.boot.kernelPackages.callPackage ./surface-gpe.nix { })
      ];

      specialisation.linux-surface.configuration = {
        imports = [ inputs.nixos-hardware.nixosModules.microsoft-surface-pro-intel ];
        boot.extraModulePackages = lib.mkForce [ ];
      };
    };
}
