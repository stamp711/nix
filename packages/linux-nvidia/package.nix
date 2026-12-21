# Shared recipe for native and cross builds; annotations follow the target system.
{
  lib,
  stdenv,
  buildLinux,
  writeText,
  removeReferencesTo,
  kernelSource,
  ...
}@args:
let
  patchGenerateConfig = import ./config/patch-generate-config { inherit lib writeText; };
  # A buildLinux variant that replaces linux-config's generateConfig script
  # with our patched version for applying and validating kernel settings.
  buildLinuxWithChecker = buildLinux.override {
    stdenv = lib.overrideExisting stdenv {
      mkDerivation =
        args:
        stdenv.mkDerivation (
          if builtins.isAttrs args && args.pname or null == "linux-config" then
            assert lib.assertMsg (
              args ? generateConfig
            ) "linux-nvidia: buildLinux config derivation changed; review checker wiring";
            lib.overrideExisting args { generateConfig = patchGenerateConfig args.generateConfig; }
          else
            args
        );
    };
  };
  nvidiaConfig = import ./config {
    inherit lib;
    inherit (kernelSource) src annotationsPath;
    arch = kernelSource.architectures.${stdenv.hostPlatform.system};
  };
  seedFile = writeText "linux-nvidia.config" nvidiaConfig.seedConfig;
in
(buildLinuxWithChecker (
  # Forward kernel build arguments; keep recipe dependencies out of the derivation.
  lib.attrsets.unionOfDisjoint
    (builtins.removeAttrs args [
      "lib"
      "stdenv"
      "buildLinux"
      "writeText"
      "removeReferencesTo"
      "kernelSource"
    ])
    {
      pname = "linux-nvidia";
      inherit (kernelSource) src;
      version = "${kernelSource.version}-nvidia";
      modDirVersion = kernelSource.version;
      # NVIDIA supplies the complete policy; nixpkgs' defaults can require options
      # beneath features that this policy disables.
      enableCommonConfig = false;
      # Load the complete adapted policy before interactive configuration, so an
      # earlier prompt can depend on a later setting (e.g. BLK_DEV_DM=y needs DAX=y).
      defconfig = "alldefconfig";
      extraMakeFlags = [ "KCONFIG_ALLCONFIG=${seedFile}" ];
      # Missing or incorrectly resolved required settings must fail the config build.
      ignoreConfigErrors = false;
      # Reuse the same policy for nixpkgs' config answers and final requested-value
      # checks: seeding alone does not detect settings that Kconfig changes or drops.
      structuredExtraConfig = nvidiaConfig.structuredConfig;

      extraMeta.platforms = builtins.attrNames kernelSource.architectures;
    }
)).overrideAttrs
  (old: {
    nativeBuildInputs = (old.nativeBuildInputs or [ ]) ++ [ removeReferencesTo ];
    # Host tools (e.g. resolve_btfids) include glibc's Linux 7.2+ arm64 UAPI headers
    # (<asm/ptrace.h>, <asm/sigcontext.h>) while shadowing <linux/types.h> from tools/include/.
    # TODO: remove once NV-Kernels includes __u128 in tools/include/{,uapi/}linux/types.h.
    postPatch = (old.postPatch or "") + ''
      for f in tools/include/linux/types.h tools/include/uapi/linux/types.h; do
        if grep -q '__u128' "$f"; then
          echo "linux-nvidia: $f now defines __u128, drop this workaround" >&2
          exit 1
        fi
      done
      substituteInPlace tools/include/linux/types.h --replace-fail \
        '#include <asm/posix_types.h>' \
        $'#include <asm/posix_types.h>\n#ifdef __SIZEOF_INT128__\ntypedef __signed__ __int128 __s128 __attribute__((aligned(16)));\ntypedef unsigned __int128 __u128 __attribute__((aligned(16)));\n#endif'
      substituteInPlace tools/include/uapi/linux/types.h --replace-fail \
        '#ifndef __ASSEMBLER__' \
        $'#ifndef __ASSEMBLER__\n#ifdef __SIZEOF_INT128__\ntypedef __signed__ __int128 __s128 __attribute__((aligned(16)));\ntypedef unsigned __int128 __u128 __attribute__((aligned(16)));\n#endif'
    '';
    # Packaging compatibility: NVIDIA enables UBSan, which embeds source filenames.
    # nixpkgs builds the sources under $dev, so Nix interprets these diagnostic
    # strings as dependencies, creating an out -> dev -> out cycle during output
    # registration. Remove these build-only references from the kernel image.
    postFixup = (old.postFixup or "") + ''
      remove-references-to -t "$dev" "$out/${old.passthru.target}"
    '';
  })
