# LLM coding assistants
{
  flake.homeModules.cli-programs = {
    programs.mcp = {
      enable = true;
      servers.exa.url = "https://mcp.exa.ai/mcp";
    };
  };
}
