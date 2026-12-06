# https://github.com/bodaay/HuggingFaceModelDownloader
{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages.hfdownloader = pkgs.buildGoModule (finalAttrs: {
        pname = "hfdownloader";
        version = "3.4.0";

        src = pkgs.fetchFromGitHub {
          owner = "bodaay";
          repo = "HuggingFaceModelDownloader";
          tag = "v${finalAttrs.version}";
          hash = "sha256-ucZGYzOvBt0P7GiraqJ8bzO3kpT+LUy6Rct9UM6pIKY=";
        };
        vendorHash = "sha256-7VBPA2f8Ts/wu4ocJAzLt5n+poYCaMKeUtiB6d3Azgw=";

        nativeBuildInputs = [ pkgs.installShellFiles ];

        subPackages = [ "cmd/hfdownloader" ];
        ldflags = [
          "-s"
          "-w"
          "-X main.Version=${finalAttrs.version}"
        ];

        postInstall = lib.optionalString (pkgs.stdenv.buildPlatform.canExecute pkgs.stdenv.hostPlatform) ''
          installShellCompletion --cmd hfdownloader \
            --bash <($out/bin/hfdownloader completion bash) \
            --zsh <($out/bin/hfdownloader completion zsh) \
            --fish <($out/bin/hfdownloader completion fish)
        '';

        meta = {
          description = "Hugging Face model downloader with GGUF-aware selection, web UI and mirror sync";
          homepage = "https://github.com/bodaay/HuggingFaceModelDownloader";
          license = lib.licenses.asl20;
          mainProgram = "hfdownloader";
        };
      });
    };
}
