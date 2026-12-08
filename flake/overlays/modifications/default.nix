{ inputs, ... }:
{
  flake.overlays.modifications = _final: prev: {

    # Globally use some packages from numtide/llm-agentx.
    inherit (inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system})
      antigravity-cli
      chatgpt
      claude-code
      cli-proxy-api
      codex
      herdr-app
      herdr-core
      ;
    pi-coding-agent = inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system}.pi;

    dsh = inputs.llm-agents.packages.${prev.stdenv.hostPlatform.system}.dsh.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        # Keep Host/Origin checks; skip browser token authentication.
        substituteInPlace \
          $out/lib/node_modules/@deepseek-ai/dsh/node_modules/@deepseek-ai/dsh-client-connection/lib/index.js \
          --replace-fail 'return this.authenticate(request, secure)?.version === COOKIE_PAYLOAD_VERSION;' \
          'return true;'
      '';
    });

    # Default clang-format to --fallback-style=none so it no-ops when no
    # .clang-format is present (instead of silently reformatting to LLVM).
    clang-tools = prev.symlinkJoin {
      name = prev.clang-tools.name;
      paths = [ prev.clang-tools ];
      nativeBuildInputs = [ prev.makeWrapper ];
      postBuild = ''
        rm -f $out/bin/clang-format
        makeWrapper ${prev.clang-tools}/bin/clang-format $out/bin/clang-format \
          --add-flags --fallback-style=none
      '';
      inherit (prev.clang-tools) meta;
    };

    # GameScope HDR toggle patch.
    # Applied in postPatch with --fuzz=0 because an upstream nixpkgs gamescope patch relies on fuzz.
    gamescope = prev.gamescope.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        patch --batch --fuzz=0 -p1 < ${./gamescope-nvidia-hdr-toggle-flicker.patch}
      '';
    });

    # Let any keyboard trigger DWT on internal touchpads.
    libinput = prev.libinput.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [ ./libinput-dwt-any-keyboard.patch ];
      # Require matching context when updating libinput.
      patchFlags = (old.patchFlags or [ "-p1" ]) ++ [ "--fuzz=0" ];
    });

    # Mihomo's fallback proxy-group: when no member passes its health-check,
    # use the LAST member as last resort instead of the first.
    mihomo = prev.mihomo.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace adapter/outboundgroup/fallback.go \
          --replace-fail 'return proxies[0]' 'return proxies[len(proxies)-1]'
      '';
    });

    zellij-unwrapped = prev.zellij-unwrapped.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        # Let `attach --config` re-bind keys.
        ./zellij-attach-keybinds.patch
      ];
      patchFlags = prev.lib.unique ((old.patchFlags or [ "-p1" ]) ++ [ "--fuzz=0" ]);
    });

    vimPlugins = prev.vimPlugins.extend (
      _: super: {

        # neovim Moduls theme
        # modus's util.lua sets the :terminal slots from bg_main/fg_main/*_intense instead of its
        # own spec bg_term_* keys (the extras use those); on light themes that makes highlights black.
        modus-themes-nvim = super.modus-themes-nvim.overrideAttrs (old: {
          postPatch = (old.postPatch or "") + ''
            substituteInPlace lua/modus-themes/util.lua \
              --replace-fail 'vim.g.terminal_color_0 = colors.bg_main' 'vim.g.terminal_color_0 = colors.bg_term_black' \
              --replace-fail 'vim.g.terminal_color_8 = colors.bg_dim' 'vim.g.terminal_color_8 = colors.bg_term_black_bright' \
              --replace-fail 'vim.g.terminal_color_7 = colors.fg_main' 'vim.g.terminal_color_7 = colors.bg_term_white' \
              --replace-fail 'vim.g.terminal_color_15 = colors.fg_dim' 'vim.g.terminal_color_15 = colors.bg_term_white_bright' \
              --replace-fail 'vim.g.terminal_color_1 = colors.red' 'vim.g.terminal_color_1 = colors.bg_term_red' \
              --replace-fail 'vim.g.terminal_color_9 = colors.red_intense' 'vim.g.terminal_color_9 = colors.bg_term_red_bright' \
              --replace-fail 'vim.g.terminal_color_2 = colors.green' 'vim.g.terminal_color_2 = colors.bg_term_green' \
              --replace-fail 'vim.g.terminal_color_10 = colors.green_intense' 'vim.g.terminal_color_10 = colors.bg_term_green_bright' \
              --replace-fail 'vim.g.terminal_color_3 = colors.yellow' 'vim.g.terminal_color_3 = colors.bg_term_yellow' \
              --replace-fail 'vim.g.terminal_color_11 = colors.yellow_intense' 'vim.g.terminal_color_11 = colors.bg_term_yellow_bright' \
              --replace-fail 'vim.g.terminal_color_4 = colors.blue' 'vim.g.terminal_color_4 = colors.bg_term_blue' \
              --replace-fail 'vim.g.terminal_color_12 = colors.blue_intense' 'vim.g.terminal_color_12 = colors.bg_term_blue_bright' \
              --replace-fail 'vim.g.terminal_color_5 = colors.magenta' 'vim.g.terminal_color_5 = colors.bg_term_magenta' \
              --replace-fail 'vim.g.terminal_color_13 = colors.magenta_intense' 'vim.g.terminal_color_13 = colors.bg_term_magenta_bright' \
              --replace-fail 'vim.g.terminal_color_6 = colors.cyan' 'vim.g.terminal_color_6 = colors.bg_term_cyan' \
              --replace-fail 'vim.g.terminal_color_14 = colors.cyan_intense' 'vim.g.terminal_color_14 = colors.bg_term_cyan_bright'
          '';
        });

        # closingLine foldtext option.
        nvim-origami = super.nvim-origami.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [ ./origami-closingline.patch ];
          patchFlags = (old.patchFlags or [ "-p1" ]) ++ [ "--fuzz=0" ];
        });

      }
    );

  };
}
