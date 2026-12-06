# Reports a program's resume command to the terminal via OSC 7577.
{
  perSystem =
    { pkgs, ... }:
    {
      packages.osc7577-report = pkgs.writeShellApplication {
        name = "osc7577-report";
        runtimeInputs = [ pkgs.coreutils ];
        text = builtins.readFile ./osc7577-report.sh;
      };
    };
}
