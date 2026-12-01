{
  stdenv,
  fetchpatch,
  kernel,
  kernelModuleMakeFlags,
}:
stdenv.mkDerivation {
  pname = "soundwire-intel";
  inherit (kernel) version src;
  patches = [
    # Firmware declares the RT1320 twice, preventing sof_sdw from registering.
    (fetchpatch {
      url = "https://patchwork.kernel.org/project/alsa-devel/patch/20260913210849.6446-1-lsa.uz@pm.me/mbox/";
      hash = "sha256-Zz8xRiQeI2U7TLIPGRVYgLUiliBXdk54fr4WatFyCZE=";
    })
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies;
  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
  ];
  preBuild = ''makeFlagsArray+=("M=$PWD/drivers/soundwire")'';
  buildFlags = [ "soundwire-intel.ko" ];
  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/lib/modules/${kernel.modDirVersion}/updates" "drivers/soundwire/soundwire-intel.ko"
    runHook postInstall
  '';
}
