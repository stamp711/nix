{
  flake.nixosModules.linux-gaming =
    { pkgs, ... }:
    {
      programs.gamescope = {
        enable = true;
        enableWsi = true;
        # bwrap: setuid use of bubblewrap is not supported in this build
        # https://github.com/NixOS/nixpkgs/issues/523200
        capSysNice = false;
      };

      # mangoapp for `gamescope --mangoapp`; gamescope runs on host so
      # needs the binary on host PATH (Steam FHS doesn't reach gamescope).
      environment.systemPackages = [ pkgs.mangohud ];
    };
}
