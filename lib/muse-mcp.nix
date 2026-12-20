{ lib }:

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
lib.mapAttrs (_: toMuseServer)
