{ config, lib, ... }:

let
  # Muse reads ${VAR} where the shared MCP definition uses OpenCode's {env:VAR}.
  museEnv = lib.replaceStrings [ "{env:" "}" ] [ "\${" "}" ];

  toMuseServer =
    server:
    if (server.url or null) != null then
      {
        transport = "streamable_http";
        inherit (server) url;
        headers = lib.mapAttrs (_: museEnv) (server.headers or { });
        mode = "optional";
      }
    else
      {
        transport = "stdio";
        inherit (server) command;
        args = server.args or [ ];
        env = lib.mapAttrs (_: museEnv) (server.env or { });
        mode = "optional";
      };
in
{
  xdg.configFile."muse/settings.json".text = builtins.toJSON {
    schema_version = 1;
    provider = "meta";
    model = "muse-spark-1.3";
    model_reasoning_efforts."muse-spark-1.3" = "medium";
    tui.foreign_context_notice_shown = true;
    mcpServers = lib.mapAttrs (_: toMuseServer) config.programs.mcp.servers;
    contributor_mode_enabled = true;
    contributor_mode_disclosure_acknowledged = true;
  };
}
