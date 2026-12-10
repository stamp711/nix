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
  flake.nixosModules.cli-programs =
    { pkgs, ... }:
    {
      # Expose xterm-rex in /run/current-system/sw/share/terminfo so sudo/su find it.
      environment.systemPackages = [ inputs.rex.packages.${pkgs.stdenv.hostPlatform.system}.rex ];
      # Systemd owns rex.service; prevent remote SSH reconnects from spawning a throwaway server during shutdown or restarts.
      environment.sessionVariables.REX_AUTOSTART = "0";
    };

  flake.homeModules.cli-programs =
    { config, pkgs, ... }:
    {
      imports = [ inputs.rex.homeModules.default ];

      programs.rex.enable = true;
      services.rex.enable = pkgs.stdenv.hostPlatform.isLinux;

      # Upstream rex package omits shell completions; generate them here.
      home.packages = [
        (pkgs.runCommand "rex-completions" { nativeBuildInputs = [ pkgs.installShellFiles ]; } ''
          rex=${lib.getExe config.programs.rex.package}
          installShellCompletion --cmd rex \
            --bash <("$rex" completion bash) \
            --zsh <("$rex" completion zsh) \
            --fish <("$rex" completion fish)
        '')
      ];

      programs.rex.config = /* lua */ ''
        -- TODO: drop once Rex ships a built-in agy resume rule.
        -- Built-in resume rules already cover claude, codex, and pi; add agy and omp here.
        -- detect = true preserves idle auto-resumed sessions; OSC 7577 replaces it on report.
        rex.set("resume.trust.agy", {
          command = { "agy", "--resume", rex.match.uuid() },
          detect = true,
        })

        -- TODO: drop once Rex ships a built-in omp resume rule.
        rex.set("resume.trust.omp", {
          command = { "omp", "--restore", rex.match.under("${config.home.homeDirectory}/${config.my.omp.configDir}/sessions") },
        })

        rex.set("resume.trust.nvim", {
          command = { "nvim", "-S", rex.match.under("${config.xdg.stateHome}/nvim/osc7577") },
        })

        rex.set("resume.trust.jjui", {
          command = { "jjui" },
          detect = true,
        })
      '';

      # Reload init.lua in a running server when it changes, without restarting sessions.
      xdg.configFile."rex/init.lua".onChange = ''
        ${lib.getExe config.programs.rex.package} --autostart=false config reload >/dev/null || true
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
