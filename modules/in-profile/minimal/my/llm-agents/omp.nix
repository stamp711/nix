{
  flake.homeModules.my =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      cfg = config.my.omp;
      yamlFormat = pkgs.formats.yaml { };
      jsonFormat = pkgs.formats.json { };
    in
    {
      options.my.omp = {
        enable = lib.mkEnableOption "Oh My Pi (omp) coding agent";
        package = lib.mkPackageOption pkgs "omp" { };
        configDir = lib.mkOption {
          type = lib.types.str;
          default = ".omp/agent";
          description = "Path to the omp agent directory, relative to $HOME.";
        };
        enableMcpIntegration = lib.mkEnableOption "MCP server integration from programs.mcp.servers";
        models = lib.mkOption {
          inherit (yamlFormat) type;
          default = { };
          description = "Model and provider configuration written to models.yml under configDir.";
        };
      };

      config = lib.mkIf cfg.enable {
        home.packages = [ cfg.package ];

        home.file = {
          "${cfg.configDir}/mcp.json" =
            lib.mkIf
              (cfg.enableMcpIntegration && config.programs.mcp.enable && config.programs.mcp.servers != { })
              {
                source = jsonFormat.generate "omp-mcp.json" {
                  mcpServers = lib.mapAttrs (
                    _: server: lib.hm.mcp.transformMcpServer { inherit server; }
                  ) config.programs.mcp.servers;
                };
              };

          "${cfg.configDir}/models.yml" = lib.mkIf (cfg.models != { }) {
            source = yamlFormat.generate "omp-models.yml" cfg.models;
          };
        };
      };
    };
}
