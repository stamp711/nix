let
  # Release tag resolves to 16b568a79f2406d7129c3ba0e15a84b04a28f31d.
  tag = "Ubuntu-nvidia-7.0-7.0.0-1030.32_24.04.1";
  version = "7.0.14";
in
{
  inherit tag version;

  # Nix system names mapped to the architecture names used by the annotations.
  architectures = {
    aarch64-linux = "arm64";
    x86_64-linux = "amd64";
  };

  annotationsPath = "debian.nvidia-7.0/config/annotations";

  # The annotations are read during evaluation. Use the evaluator's pinned
  # fetcher so that doing so never builds a Linux fetch derivation on Darwin.
  src = builtins.fetchTree {
    type = "tarball";
    url = "https://github.com/NVIDIA/NV-Kernels/archive/refs/tags/${tag}.tar.gz";
    narHash = "sha256-bJLETYZi03h207MCX38f4JOqMkwPq+7ykfGCtTCCE1w=";
  };
}
