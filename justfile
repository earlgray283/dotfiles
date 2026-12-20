# CI runs these recipes via `nix run .#just` (pinned to this flake's nixpkgs), so edits here change CI.
# Keep the comment above each recipe to one line: `just --list` shows only the last line.

set shell := ["bash", "-euo", "pipefail", "-c"]

mise := 'mise --cd "' + justfile_directory() / 'mise"'

# The global config is a read-only store copy of mise/mise.toml; mise must not try to lock it.
export MISE_IGNORED_CONFIG_PATHS := env_var("HOME") / ".config/mise/config.toml"

_default:
    @just --list

# Report dead nix code.
lint *args="--fail":
    nix run .#deadnix -- {{args}} .

# Same lint, but rewrites the sources instead of only reporting.
lint-fix: (lint "-e")

# Format all sources with the flake formatter.
fmt:
    nix fmt

# Run nix flake check.
flake-check:
    nix flake check --print-build-logs

_build attr:
    nix build --print-build-logs --no-link .#{{attr}}

build-home-manager: (_build "homeConfigurations.earlgray.activationPackage")
build-darwin: (_build "darwinConfigurations.makabeee-macbook-pro.system")

# Run tests/<name>-test.sh for each name.
test *names:
    for t in {{names}}; do bash "tests/$t-test.sh"; done

# CI plus mise-config, which needs a mise install (CI calls the recipes one by one, for per-step logs).
check: flake-check lint (test "home-manager-boundaries mise-config") build-home-manager build-darwin

# Apply the Home Manager configuration.
switch-home-manager:
    home-manager switch --flake .#earlgray
# Apply the nix-darwin configuration (sudo).
switch-darwin-rebuild:
    sudo darwin-rebuild switch --flake .

# Apply nix-darwin (Homebrew provides AeroSpace), then Home Manager.
switch-all: switch-darwin-rebuild switch-home-manager

# Install or update AI CLIs through their official installers: all, or the names given (claude-code codex muse-code opencode antigravity-cli).
[script("bash")]
install-ai *names:
    set -euo pipefail
    names="{{names}}"; : "${names:=claude-code codex muse-code opencode antigravity-cli}"
    for n in $names; do
      case $n in
        claude-code) nix run .#claude-code-installer -- latest ;;
        opencode) nix run .#opencode-installer -- --no-modify-path ;;
        codex|muse-code|antigravity-cli) nix run ".#$n-installer" ;;
        *) echo "unknown AI CLI: $n" >&2; exit 1 ;;
      esac
    done

# Update AI CLIs through their native updaters: all, or the names given; muse-code has none, so its installer reruns.
[script("bash")]
update-ai *names:
    set -euo pipefail
    names="{{names}}"; : "${names:=claude-code codex muse-code opencode antigravity-cli}"
    for n in $names; do
      case $n in
        claude-code) claude update ;;
        codex) codex update ;;
        opencode) opencode upgrade ;;
        antigravity-cli) agy update ;;
        muse-code) nix run .#muse-code-installer ;;
        *) echo "unknown AI CLI: $n" >&2; exit 1 ;;
      esac
    done

# First-time setup: install mise itself into ~/.local/bin through the official installer.
bootstrap-mise:
    curl -fsSL https://mise.run | sh
    ~/.local/bin/mise --version

# First-time setup: install rustup and the stable toolchain through the official installer.
bootstrap-rustup:
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path --default-toolchain stable -c rust-analyzer
    ~/.cargo/bin/rustup --version

# Update the Rust toolchains managed by rustup.
update-rustup:
    ~/.cargo/bin/rustup self update
    ~/.cargo/bin/rustup update

# Install every tool pinned by the tracked mise configuration.
install-mise: && install-completions
    {{mise}} install --locked --yes

# Generate zsh completions from each CLI itself into ~/.local/share/zsh/site-functions.
[script("bash")]
install-completions:
    set -uo pipefail
    # Shims resolve tools through the global config that this justfile tells mise to ignore.
    unset MISE_IGNORED_CONFIG_PATHS
    export PATH="$HOME/.local/bin:$HOME/.local/share/mise/shims:$PATH"
    dir="$HOME/.local/share/zsh/site-functions"
    mkdir -p "$dir"
    # name|command that prints the zsh completion; just's comes from nix (home-manager/zsh.nix).
    while IFS='|' read -r name cmd; do
      if out=$(bash -c "$cmd" 2>/dev/null) && [[ -n $out ]]; then
        printf '%s\n' "$out" > "$dir/_$name"
      else
        echo "SKIP $name: '$cmd' failed" >&2
      fi
    done <<'EOF'
    bat|bat --completion zsh
    buf|buf completion zsh
    bun|bun completions zsh
    colima|colima completion zsh
    delta|delta --generate-completion zsh
    docker|docker completion zsh
    dprint|dprint completions zsh
    fd|fd --gen-completions zsh
    gh|gh completion -s zsh
    gitleaks|gitleaks completion zsh
    golangci-lint|golangci-lint completion zsh
    herdr|herdr completion zsh
    lazygit|lazygit completion zsh
    limactl|limactl completion zsh
    mise|mise completion zsh
    op|op completion zsh
    rg|rg --generate complete-zsh
    starship|starship completions zsh
    taplo|taplo completions zsh
    uv|uv generate-shell-completion zsh
    wt|wt config shell completions zsh
    EOF

# Upgrade mise tool pins and refresh their lock metadata; keeps old versions until the new lock is switched in.
update-mise:
    ~/.local/bin/mise self-update --yes
    {{mise}} upgrade --bump --yes --exclude python
    {{mise}} upgrade --yes python
    {{mise}} lock --platform macos-arm64 --yes

# Remove unused mise tool versions; run after switch-home-manager, because shims follow the switched-in lock.
prune-mise:
    {{mise}} prune --yes

# Bump flake inputs. Apply with switch-home-manager.
update-nix:
    NIX_CONFIG="access-tokens = github.com=${GH_TOKEN:-$(gh auth token)}" nix flake update

# Upgrade Homebrew formulae and casks to the versions in the tap inputs of flake.lock (move them with update-nix).
update-brew:
    /opt/homebrew/bin/brew upgrade --greedy
    /opt/homebrew/bin/brew cleanup

# Upgrade everything: flake inputs, AI CLIs, mise tools, Rust toolchains, Homebrew. Does not switch.
update: update-nix update-ai update-mise update-rustup update-brew

# Update everything, apply it with switch-home-manager, then prune old mise versions and refresh completions.
upgrade: update switch-home-manager && prune-mise install-completions

# CI only: re-resolve mise lock entries without installing anything (runs on Linux); python stays capped for gcloud.
ci-update-mise-lock:
    {{mise}} lock --bump --platform macos-arm64 --yes $(python3 -c 'import tomllib; print(*(t for t in tomllib.load(open("mise/mise.toml", "rb"))["tools"] if t != "python"))')
