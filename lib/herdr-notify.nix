{ pkgs }:

let
  script = pkgs.writeShellScript "herdr-notify" ''
    set -uo pipefail
    export PATH=${pkgs.jq}/bin:$PATH
    herdr="''${HERDR_BIN_PATH:-herdr}"
    terminal=com.mitchellh.ghostty

    json="''${HERDR_PLUGIN_EVENT_JSON:-}"
    [ -n "$json" ] || exit 0
    pane=$(jq -r '.data.pane_id // empty' <<<"$json")
    [ -n "$pane" ] || exit 0

    [ "''${HERDR_PLUGIN_EVENT:-}" = "pane.focused" ] && exit 0

    status=$(jq -r '.data.agent_status // empty' <<<"$json" | tr '[:upper:]' '[:lower:]')
    case "$status" in
      done) glyph="✓"; headline="Finished" ;;
      blocked) glyph="⚠"; headline="Needs your input" ;;
      *) exit 0 ;;
    esac

    agent=$("$herdr" agent list | jq -c --arg p "$pane" '[.result.agents[] | select(.pane_id == $p)] | first // empty')
    [ -n "$agent" ] || exit 0

    # Staying quiet while the pane is on screen avoids a banner for output the user is reading.
    front=$(lsappinfo info -only bundleid "$(lsappinfo front)" | sed -n 's/.*bundleID="\(.*\)"/\1/p')
    if [ "$front" = "$terminal" ] && [ "$(jq -r '.focused' <<<"$agent")" = true ]; then
      exit 0
    fi

    ws=$(jq -r '.workspace_id' <<<"$agent")
    label=$("$herdr" workspace list | jq -r --arg w "$ws" '[.result.workspaces[] | select(.workspace_id == $w)] | first | "\(.label)\t\(.number)"')
    name=''${label%%$'\t'*}
    number=''${label##*$'\t'}
    detail=$(jq -r '.terminal_title_stripped // .cwd' <<<"$agent")

    # Arguments go through argv so pane titles are never parsed as AppleScript.
    /usr/bin/osascript \
      -e 'on run argv' \
      -e 'display notification (item 3 of argv) with title (item 1 of argv) subtitle (item 2 of argv)' \
      -e 'end run' \
      "$glyph $name" "$detail" "$headline · workspace $number" >/dev/null 2>&1
  '';
in
pkgs.runCommand "herdr-notify-plugin" { } ''
  mkdir -p "$out"
  cat > "$out/herdr-plugin.toml" <<TOML
  id = "agent-notify"
  name = "Agent notifications"
  version = "0.1.0"
  min_herdr_version = "0.9.5"
  platforms = ["macos"]
  description = "macOS notifications when an agent finishes or needs input."

  [[events]]
  on = "pane.agent_status_changed"
  command = ["${script}"]

  TOML
  sed -i 's/^  //' "$out/herdr-plugin.toml"
''
