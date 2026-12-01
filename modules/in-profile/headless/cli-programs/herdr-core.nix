{
  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.herdr-core ];
      my.llm-agents.skills.herdr-core = "${pkgs.herdr-core}/share/skills/herdr-core/herdr-core";
    };
}
