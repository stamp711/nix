{
  flake.homeModules.cli-programs =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.my.rex-pack ];
      my.llm-agents.skills.rex-pack = pkgs.my.rex-pack.skill;
    };
}
