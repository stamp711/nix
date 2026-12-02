{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages.differential = pkgs.rustPlatform.buildRustPackage (finalAttrs: {
        pname = "differential";
        version = "0.14.1";

        src = pkgs.fetchFromGitHub {
          owner = "thepartly";
          repo = "differential";
          tag = "v${finalAttrs.version}";
          hash = "sha256-pWbDiKKIdEbtrKuVvOdOpqs2Inpav+5lQZINxxZ8O7w=";
        };
        cargoHash = "sha256-EqspagD8YEwcTKld1MHs12E7RzT7GInAFfPKYSYmZyg=";

        nativeBuildInputs = [
          pkgs.makeBinaryWrapper
          pkgs.pkg-config
        ];
        buildInputs = [ pkgs.oniguruma ];
        nativeCheckInputs = [ pkgs.gitMinimal ];

        postInstall = ''
          for bin in dfr differential; do
            wrapProgram "$out/bin/$bin" --suffix PATH : "${lib.makeBinPath [ pkgs.gitMinimal ]}"
          done
        '';

        meta = {
          description = "Terminal reviewer that groups Git changes by semantic similarity";
          homepage = "https://github.com/thepartly/differential";
          license = with lib.licenses; [
            mit
            asl20
          ];
          mainProgram = "dfr";
        };
      });
    };
}
