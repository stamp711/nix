{
  flake.homeModules.desktop-linux =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.herdr-app ];
    };

  flake.darwinModules.desktop-darwin = {
    homebrew.casks = [ "herdr-app" ];
  };
}
