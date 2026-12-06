# Report Neovim sessions via OSC 7577 so terminals (Rex, ...) can resume them after a restart.
{ inputs, ... }:
{
  flake.nixvimModules.default =
    { pkgs, ... }:
    {
      extraPlugins = [
        (pkgs.vimUtils.buildVimPlugin {
          pname = "nvim-osc7577";
          version = inputs.nvim-osc7577.shortRev;
          src = inputs.nvim-osc7577;
        })
      ];

      # Nixvim wraps neovim-unwrapped, so realpath(exepath("nvim")) != realpath(v:progpath).
      # Pin cmd to "nvim" so Rex matches the trust rule and resumes the wrapped binary.
      globals.osc7577.cmd = "nvim";
    };
}
