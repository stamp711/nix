{
  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      home.packages = with pkgs; [ my.differential ];

      # xdg.configFile."differential/config.toml".text = ''
      #   [grouping]
      #   agent = "codex"
      # '';
    };
}
