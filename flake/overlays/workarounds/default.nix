{
  flake.overlays.workarounds = _: prev: {

    # 2026-12-10
    # age 1.4.0 writes p256tagv2 stanzas that age-plugin-tpm 1.0.1 cannot decrypt.
    # TODO: remove once https://github.com/Foxboron/age-plugin-tpm/issues/51 is fixed in nixpkgs.
    age =
      assert (prev.age-plugin-tpm.override { inherit (prev) age; }).meta.broken;
      prev.age.overrideAttrs (finalAttrs: {
        version = "1.3.2";
        src = prev.fetchFromGitHub {
          owner = "FiloSottile";
          repo = "age";
          tag = "v${finalAttrs.version}";
          hash = "sha256-A1VUzovKWxwelSc9/xofBwTfbRil9t75fRavb5p2JlA=";
        };
      });

    # 2026-12-20
    # ALVR's ffmpeg 6.0 fails to compile against svt-av1 4.1.0.
    # TODO: remove once nixpkgs includes https://github.com/NixOS/nixpkgs/pull/604148.
    alvr =
      assert builtins.elem "--enable-libsvtav1" prev.alvr.passthru.ffmpeg-alvr.configureFlags;
      prev.alvr.override {
        ffmpeg-alvr = prev.alvr.passthru.ffmpeg-alvr.override {
          ffmpeg_6 = prev.ffmpeg_6.override { withSvtav1 = false; };
        };
      };

    # 2026-09-24
    # nixpkgs installs Nsight Compute's host/, target/ and sections/ dirs under bin/,
    # so bin/host shadows host(1) in every buildEnv. Expose the launchers only.
    # TODO: remove once nixpkgs moves them out of bin/.
    cudaPackages = prev.cudaPackages.overrideScope (
      _: cprev: {
        nsight_compute =
          prev.runCommand cprev.nsight_compute.name { inherit (cprev.nsight_compute) meta; }
            ''
              [ -d ${cprev.nsight_compute}/bin/host ] || { echo "nsight_compute: bin/host is gone, drop this workaround" >&2; exit 1; }
              mkdir -p $out/bin
              ln -s ${cprev.nsight_compute}/bin/ncu{,-ui} $out/bin/
            '';
      }
    );

    # 2026-09-29
    # Forward pane cursor colors (OSC 12/112) so Neovim can use its themed cursor.
    # TODO: remove once nixpkgs includes https://github.com/zellij-org/zellij/pull/5457.
    # zellij-unwrapped = prev.zellij-unwrapped.overrideAttrs (old: {
    #   patches = (old.patches or [ ]) ++ [
    #     # Rebased for 0.46.0's terminal teardown and live-view cursor handling.
    #     ./zellij-cursor-color.patch
    #   ];
    #   patchFlags = (old.patchFlags or [ "-p1" ]) ++ [ "--fuzz=0" ];
    # });

  };
}
