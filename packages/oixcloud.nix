# Where oixcloud comes from: a macOS build off the releases, a Linux build that exists
# only inside their OCI image.
{ lib, ... }:
let
  version = "v0.0.89";
  # The value in the release's own SHA256SUMS.
  sha256 = "d169fd677a726cfb40f2f9178d1c15df0c0a87e41cb1fa6d919e95b4f8496747";
  # The Linux build, for hosts that run it as a container.
  imageDigest = "sha256:8aa2241390dce9f6a5e31de4723b6a04e3425f9d5542200562d53fabcf0b816b";
in
{
  flake.lib.oixcloudImage = "ghcr.io/pickrui/oixcloud-external-proxy-program@${imageDigest}";

  # Guarded on system: reading pkgs to decide the shape makes perSystem recurse.
  perSystem =
    { pkgs, system, ... }:
    lib.optionalAttrs (system == "aarch64-darwin") {
      packages.oixcloud = pkgs.stdenv.mkDerivation {
        pname = "oixcloud-external-proxy-program";
        inherit version;

        src = pkgs.fetchurl {
          url = "https://github.com/pickrui/oixcloud-external-proxy-program/releases/download/${version}/oixcloud-external-proxy-program-arm64";
          inherit sha256;
        };

        dontUnpack = true;
        dontStrip = true; # Signed by the vendor; stripping would break LC_CODE_SIGNATURE.
        installPhase = "install -Dm755 $src $out/bin/oixcloud-external-proxy-program";

        meta = {
          description = "oixCloud external-proxy helper";
          homepage = "https://github.com/pickrui/oixcloud-external-proxy-program";
          # No license published.
          license = pkgs.lib.licenses.unfree;
          platforms = [ "aarch64-darwin" ];
          mainProgram = "oixcloud-external-proxy-program";
        };
      };
    };
}
