{
  lib,
  pkgs,
  aiExtensions,
  ...
}:

let
  herdrIntegrations = import ../lib/herdr-integrations.nix { inherit pkgs; };
in
{
  programs.opencode = {
    enable = true;

    package = null;

    enableMcpIntegration = true;

    context = ./ai/instructions.md;

    skills = aiExtensions.opencodeSkills;

    settings = {
      autoupdate = false;
      permission = import ../lib/ai-permissions.nix { inherit lib; } (import ./ai/permissions.nix);
      plugin = [
        "superpowers@git+https://github.com/obra/superpowers.git"
      ];
    };
  };

  xdg.configFile."opencode/plugins/herdr-agent-state.js".source = herdrIntegrations.opencodePlugin;
}
