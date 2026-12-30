{
  flake.overlays.workarounds = _: prev: {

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

    # 2026-12-21
    # bpftop 0.9.1's vendored libbpf-sys 1.5.0 shadows <linux/types.h> without __u128,
    # breaking <asm/sigcontext.h> and <asm/ptrace.h> with Linux 7.x headers on aarch64.
    # TODO: remove once bpftop updates libbpf-sys (>= 1.6.0).
    bpftop =
      if prev.stdenv.hostPlatform.isAarch64 then
        let
          u128Header = prev.writeText "libbpf-u128.h" ''
            #ifdef __SIZEOF_INT128__
            typedef __signed__ __int128 __s128 __attribute__((aligned(16)));
            typedef unsigned __int128 __u128 __attribute__((aligned(16)));
            #endif
          '';
        in
        prev.bpftop.overrideAttrs (old: {
          preConfigure = (old.preConfigure or "") + ''
            types_h=( "$cargoDeps"/*/libbpf-sys-*/libbpf/include/linux/types.h )
            if [ "''${#types_h[@]}" -ne 1 ] || grep -q '__u128' "''${types_h[0]}"; then
              echo "bpftop: vendored libbpf-sys now defines __u128, drop this workaround" >&2
              exit 1
            fi
          '';
          env = (old.env or { }) // {
            LIBBPF_SYS_EXTRA_CFLAGS = "-include ${u128Header}";
          };
        })
      else
        prev.bpftop;

  };
}
