{ inputs, ... }:
{
  flake.homeModules.cli-programs =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.pi-coding-agent.enable = true;

      home.file = lib.mkIf config.programs.pi-coding-agent.enable {
        "${config.programs.pi-coding-agent.configDir}/extensions/pi-compact-tools".source =
          inputs.pi-compact-tools;

        # TODO: remove once Home Manager manages Pi MCP servers.
        "${config.programs.pi-coding-agent.configDir}/mcp.json" =
          lib.mkIf (config.programs.mcp.enable && config.programs.mcp.servers != { })
            {
              source = (pkgs.formats.json { }).generate "pi-mcp.json" {
                "$schema" = "https://pi.dev/schemas/mcp.schema.json";
                mcpServers = lib.mapAttrs (
                  _: server:
                  lib.hm.mcp.transformMcpServer {
                    inherit server;
                    mkFileRef = p: "!cat ${lib.escapeShellArg p}";
                  }
                ) config.programs.mcp.servers;
              };
            };
      };
    };
}
