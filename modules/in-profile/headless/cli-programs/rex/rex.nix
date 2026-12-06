{ inputs, lib, ... }:
let
  posixPathGuard = ''
    if [ -n "''${REX_BIN_DIR:-}" ]; then
      case "$PATH" in
        "$REX_BIN_DIR" | "$REX_BIN_DIR":*) ;;
        *) export PATH="$REX_BIN_DIR:$PATH" ;;
      esac
    fi
  '';
in
{
  flake.homeModules.cli-programs =
    { config, pkgs, ... }:
    {
      imports = [ inputs.rex.homeModules.default ];

      programs.rex.enable = true;
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

      programs.rex.config = /* lua */ ''
        -- TODO: drop once Rex ships a built-in agy resume rule.
        -- Built-in resume rules already cover claude and codex; add agy here.
        rex.set("resume.trust.agy", {
          command = { "agy", "--resume", rex.match.uuid() },
        })
      '';

      # Rex spawns login shells with REX_BIN_DIR prepended to PATH, which
      # NixOS/nix-darwin login init overwrites; restore it here.
      programs.zsh.profileExtra = lib.mkAfter posixPathGuard;
      programs.bash.profileExtra = lib.mkAfter posixPathGuard;
      programs.fish.loginShellInit = lib.mkAfter ''
        if set -q REX_BIN_DIR; and test -n "$REX_BIN_DIR"
          fish_add_path --prepend --move "$REX_BIN_DIR"
        end
      '';

      my.llm-agents.skills.rex = pkgs.runCommand "rex-skill" { } ''
        HOME="$PWD" ${lib.getExe config.programs.rex.package} skill setup --agent codex --session-naming=false
        cp -r .agents/skills/rex "$out"
      '';

    };
}
