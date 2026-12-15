{
  flake.nixosModules.linux-gaming =
    { pkgs, ... }:
    {
      programs.gamescope = {
        enable = true;
        enableWsi = true;
        capSysNice = true;
      };

      # mangoapp for `gamescope --mangoapp`; gamescope runs on host so
      # needs the binary on host PATH (Steam FHS doesn't reach gamescope).
      environment.systemPackages = [ pkgs.mangohud ];
    };
}
