{ inputs, ... }:
{
  perSystem =
    { lib, pkgs, ... }:
    let
      src = inputs.session-migrate;
      date = lib.concatStringsSep "-" [
        (builtins.substring 0 4 src.lastModifiedDate)
        (builtins.substring 4 2 src.lastModifiedDate)
        (builtins.substring 6 2 src.lastModifiedDate)
      ];
    in
    {
      packages.smigrate = pkgs.python3Packages.buildPythonApplication {
        pname = "session-migrate";
        version = "${(lib.importTOML "${src}/pyproject.toml").project.version}-unstable-${date}";
        pyproject = true;

        inherit src;

        build-system = [ pkgs.python3Packages.hatchling ];

        # Full route-matrix pytest suite takes ~5 min single-threaded.
        doCheck = false;

        pythonImportsCheck = [ "session_migrate" ];

        meta = {
          description = "Migrate native coding-agent sessions across terminal harnesses";
          homepage = "https://github.com/xhluca/session-migrate";
          license = lib.licenses.mit;
          mainProgram = "smigrate";
        };
      };
    };
}
