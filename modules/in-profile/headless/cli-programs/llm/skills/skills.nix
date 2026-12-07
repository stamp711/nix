{
  inputs,
  lib,
  self,
  ...
}:
let
  skills = lib.mapAttrs' (name: _: lib.nameValuePair name (./. + "/${name}")) (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./.)
  );
in
{
  flake.homeModules.cli-programs.my.llm-agents.skills = self.lib.mergeDisjoint [
    skills
    { ponytail = "${inputs.ponytail}/skills/ponytail"; }
  ];
}
