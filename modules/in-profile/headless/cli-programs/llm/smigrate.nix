{
  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.my.smigrate ];
    };
}
