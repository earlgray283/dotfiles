---
name: verify
description: Run the dotfiles verification chain (fmt, lint, build, relevant tests) after editing Nix or mise config in this repository.
disable-model-invocation: true
---

# Verify

Run in order and stop at the first failure. Report the failing output as-is.

1. `git status --short` to see what changed. New files must be `git add`ed first: the flake only evaluates tracked files.
2. `just fmt`
3. `just lint`
4. `just build-home-manager`
5. Tests for the touched area, with `just test <name>`:
   - `home-manager/` or `lib/` changes: `home-manager-boundaries`
   - `mise/mise.toml` changes: `mise-config` (needs `just install-mise`)
6. If `nix-darwin/` changed: `just build-darwin`.

Do not run `just switch-*` or `just update*` here; apply only when the user asks.
