{ config, lib, ... }:

{
  xdg.configFile."muse/settings.json".text = builtins.toJSON {
    schema_version = 1;
    provider = "meta";
    model = "muse-spark-1.3";
    model_reasoning_efforts."muse-spark-1.3" = "medium";
    tui.foreign_context_notice_shown = true;
    mcpServers = import ../../lib/muse-mcp.nix { inherit lib; } config.programs.mcp.servers;
    contributor_mode_enabled = true;
    contributor_mode_disclosure_acknowledged = true;
  };
}
