{
  # No Linux GUI yet.
  flake.darwinModules.desktop-darwin = {
    homebrew.casks = [ "rex-app" ];
  };
}
