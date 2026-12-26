{ inputs, lib, ... }:
let
  nixConfig = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    extra-substituters = [
      # cache.nixos.org's priority is 40.
      "https://cache.numtide.com?priority=45" # serves no priority => 0
      "https://nix-community.cachix.org" # 41
      "https://cache.flox.dev" # 41
      "https://cache.nixos-cuda.org" # 50
    ];
    extra-trusted-public-keys = [
      "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
      "flox-cache-public-1:7F4OyH7ZCnFhcze3fJdfyXYLQw/aV7GEed86nQ7IsOs="
      "cache.nixos-cuda.org:74DUi4Ye579gUqzH4ziL9IyiJBlDpMRn9MBN8oNan9M="
    ];
    # Build from source when substitution fails, and stop asking a failing cache for a minute.
    fallback = true;
  };
in
{

  flake.homeModules.core =
    { pkgs, ... }:
    {
      nix.package = lib.mkDefault pkgs.nix; # HM nixos integration also sets it
      nix.registry.nixpkgs.flake = inputs.nixpkgs;
      nix.settings = nixConfig;
      xdg.configFile."nixpkgs/config.nix".text = ''
        { allowUnfree = true; allowUnfreePredicate = _: true; }
      '';
    };

  flake.darwinModules.core = {
    nix.channel.enable = false;
    nix.registry.nixpkgs.flake = inputs.nixpkgs;
    nix.settings = lib.attrsets.unionOfDisjoint nixConfig {
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@admin"
      ];
    };
  };

  flake.nixosModules.core = {
    nix.channel.enable = false;
    nix.registry.nixpkgs.flake = inputs.nixpkgs;
    nix.settings = lib.attrsets.unionOfDisjoint nixConfig {
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
    };
    # Cap both RAM and swap so cgroup OOM kills runaway builds.
    systemd.services.nix-daemon.serviceConfig = {
      MemoryMax = "80%";
      MemorySwapMax = "50%";
    };
  };

  flake.systemModules.core = { pkgs, ... }: {
    environment.systemPackages = [
      inputs.system-manager.packages.${pkgs.stdenv.hostPlatform.system}.default
    ];
    nix.enable = true;
    nix.settings = lib.attrsets.unionOfDisjoint nixConfig {
      auto-optimise-store = true;
      trusted-users = [
        "root"
        "@wheel"
      ];
      # Clear nix-path to disable channels; use flake registry instead
      nix-path = "";
    };
    # system-manager lacks nix.registry; generate the registry file directly
    environment.etc."nix/registry.json".text = builtins.toJSON {
      version = 2;
      flakes = [
        {
          from = {
            type = "indirect";
            id = "nixpkgs";
          };
          to = {
            type = "path";
            path = inputs.nixpkgs.outPath;
            inherit (inputs.nixpkgs) lastModified rev narHash;
          };
        }
      ];
    };
  };

}
