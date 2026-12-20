{
  pkgs,
  claude-plugins-official,
  anthropic-skills,
  superpowers-skills,
  google-skills,
  shadcn-ui,
  just-src,
  ponytail,
  go-modern-guidelines,
  caveman,
  cloudflare-skills,
  ...
}:

let
  aiExtensions = import ../../lib/ai-extensions.nix {
    inherit (pkgs) lib;
    config = import ./extensions.nix;
    sources = {
      claudePluginsOfficial = claude-plugins-official;
      anthropicSkills = anthropic-skills;
      superpowersSkills = superpowers-skills;
      googleSkills = google-skills;
      shadcnUi = shadcn-ui;
      justSrc = just-src;
      inherit ponytail caveman;
      cloudflareSkills = cloudflare-skills;
      goModernGuidelines = go-modern-guidelines;
      localSkills = ./skills;
    };
  };
in
{
  imports = [
    ./claude.nix
    ./mcp.nix
    ./opencode.nix
    ./muse.nix
  ];

  _module.args = { inherit aiExtensions; };
}
