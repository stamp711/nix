{
  stdenv,
  fetchpatch,
  kernel,
  kernelModuleMakeFlags,
}:
stdenv.mkDerivation {
  pname = "surface_gpe";
  inherit (kernel) version src;
  patches = [
    # Arm the lid's GPE for wake on the Intel Surface Pro 11 (SKU 2103).
    (fetchpatch {
      url = "https://github.com/linux-surface/kernel/commit/1bfb647cd119dbea7189d199b6c543e2e7621acb.patch";
      hash = "sha256-JzRQwPA/a1tkfO8ChCaQ1WpVeUhGRtObudVuW0Wvjbk=";
    })
  ];

  nativeBuildInputs = kernel.moduleBuildDependencies;
  makeFlags = kernelModuleMakeFlags ++ [
    "-C"
    "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
  ];
  preBuild = ''makeFlagsArray+=("M=$PWD/drivers/platform/surface")'';
  buildFlags = [ "surface_gpe.ko" ];
  enableParallelBuilding = true;

  installPhase = ''
    runHook preInstall
    install -Dm644 -t "$out/lib/modules/${kernel.modDirVersion}/updates" "drivers/platform/surface/surface_gpe.ko"
    runHook postInstall
  '';
}
