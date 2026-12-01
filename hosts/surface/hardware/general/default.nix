# Surface Pro 11 for Business (Intel, Lunar Lake)
{
  flake.nixosModules.surface =
    { config, ... }:
    {
      boot.extraModulePackages = [
        (config.boot.kernelPackages.callPackage ./soundwire-intel.nix { })
        (config.boot.kernelPackages.callPackage ./surface-gpe.nix { })
      ];

      # Enabling this fallback adds a full kernel build on input updates.
      # To restore it, bind inputs in the outer module and lib in the inner one.
      # specialisation.linux-surface.configuration = {
      #   imports = [ inputs.nixos-hardware.nixosModules.microsoft-surface-pro-intel ];
      #   boot.extraModulePackages = lib.mkForce [ ];
      # };
    };
}
