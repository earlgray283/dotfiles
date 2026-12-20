---
name: ai-management
description: Manage Claude Code and OpenCode models, settings, MCP servers, plugins, and skills in this dotfiles repository.
---

# AI Management

Edit only the canonical source for the requested change:

- Claude Code model, permissions, or hooks: `home-manager/ai/claude.nix`
- OpenCode or Muse Code settings: `home-manager/ai/opencode.nix`, `home-manager/ai/muse.nix`
- MCP server shared by clients: `home-manager/ai/mcp.nix`
- External plugin or Skill selection: `home-manager/ai/extensions.nix` and its flake input
- New or improved local Skill: `home-manager/ai/skills/<name>/SKILL.md`
- Shared agent instructions: `home-manager/ai/instructions.md`
- CLI installation or update commands: `lib/official-ai-installers.nix` and `justfile`

Never edit generated files under `~/.claude`, `~/.config/opencode`, or the Nix store. Run `just build-home-manager`, then apply it with `just switch-home-manager`. Use `just install-ai` only when the user requests installing or updating the CLIs.
