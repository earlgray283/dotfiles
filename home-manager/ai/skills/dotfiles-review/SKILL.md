---
name: dotfiles-review
description: Audit and modernize Home Manager, nix-darwin and per-package settings in this dotfiles repository. Use when the user asks to review, tidy, upgrade, modernize or "見直し" any module under home-manager/ or nix-darwin/, even if they name only one package.
---

# Dotfiles Review

Goal: replace hand-written or outdated settings with current upstream options, without changing behavior unless the user chose to.

## 1. Audit first (read-only)

Read every module in scope, then check each against the current option set, not memory. Confirm an option exists before proposing it:

`nix eval .#homeConfigurations.earlgray.options.programs.<name>` (attribute names) and `nix eval .#homeConfigurations.earlgray.config.programs.<name>.<opt>` (values).

Look for: eval warnings and deprecations (`nix build` output), raw `home.file` / `xdg.configFile` that a `programs.*` option covers, copied upstream presets, dead or "None configured" settings, unused Homebrew casks, schema versions the app itself flags as outdated.

Report one table: area, as-is, to-be, effect. Mark each row as "no behavior change" or "behavior change". Do not edit during the audit.

## 2. Decide

Apply no-behavior-change rows directly. For behavior-changing rows (git `pull.rebase`, `stateVersion`, removing casks), ask once, with a recommendation. Leave `stateVersion` alone unless the release notes were read.

## 3. Change one concern at a time

- Edit, `just fmt`, `just build-home-manager`, then `just switch-home-manager`.
- Prove equivalence with a diff of the generated file before and after (copy the old output first; parse TOML/JSON rather than eyeballing). Say which differences are intended.
- Verify on the real tool (`git config --get ...`, `starship prompt`, `aerospace reload-config`).
- One concern per commit, prefix `<tool>:`; commit only when asked.

## Pitfall: non-ASCII glyphs

Nerd Font and powerline glyphs (private-use code points) are silently dropped when a file is rewritten through a heredoc or a tool output. Edit such files with a script that writes `\uXXXX` explicitly, then confirm with `xxd` or Python that the code point is present in both the source and the generated file. Check that the committed file still has the glyphs before treating it as the baseline.
