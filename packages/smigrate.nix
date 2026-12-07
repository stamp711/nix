{ inputs, ... }:
{
  perSystem =
    { lib, pkgs, ... }:
    {
      packages.smigrate = pkgs.python3Packages.buildPythonApplication {
        pname = "session-migrate";
        version = "${(lib.importTOML "${inputs.session-migrate}/pyproject.toml").project.version}-${inputs.session-migrate.shortRev}";
        pyproject = true;

        src = inputs.session-migrate;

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
