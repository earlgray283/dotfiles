{ pkgs }:

let
  script = pkgs.writeShellScript "herdr-notify" ''
    set -uo pipefail
    export PATH=${pkgs.jq}/bin:$PATH
    herdr="''${HERDR_BIN_PATH:-herdr}"
    terminal=com.mitchellh.ghostty
    alerter="$HOME/.local/share/mise/shims/alerter"

    json="''${HERDR_PLUGIN_EVENT_JSON:-}"
    [ -n "$json" ] || exit 0
    pane=$(jq -r '.data.pane_id // empty' <<<"$json")
    [ -n "$pane" ] || exit 0

    [ "''${HERDR_PLUGIN_EVENT:-}" = "pane.focused" ] && exit 0

    status=$(jq -r '.data.agent_status // empty' <<<"$json" | tr '[:upper:]' '[:lower:]')
    stamp_dir="''${XDG_STATE_HOME:-$HOME/.local/state}/herdr-notify"
    stamp="$stamp_dir/''${pane//[^A-Za-z0-9]/_}"
    long_after=300
    elapsed=0
    case "$status" in
      working)
        mkdir -p "$stamp_dir"
        [ -e "$stamp" ] || date +%s >"$stamp"
        exit 0
        ;;
      done | blocked)
        if [ -r "$stamp" ]; then
          elapsed=$(( $(date +%s) - $(cat "$stamp") ))
          rm -f "$stamp"
        fi
        ;;
      *) exit 0 ;;
    esac
    case "$status" in
      done)
        if [ "$elapsed" -ge "$long_after" ]; then
          glyph="⏱"; headline="Long task finished ($((elapsed / 60))m)"; sound=Glass
        else
          glyph="✓"; headline="Finished"; sound=""
        fi
        ;;
      blocked) glyph="⚠"; headline="Needs your input"; sound=Sosumi ;;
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

    # Detached so the plugin command returns while alerter waits for a click.
    (
      result=$("$alerter" \
        --title "$glyph $name" \
        --subtitle "$detail" \
        --message "$headline · workspace $number" \
        --sender "$terminal" \
        --group "$pane" \
        --timeout 60 \
        ''${sound:+--sound "$sound"} 2>/dev/null)
      if [ "$result" = "@CONTENTCLICKED" ]; then
        "$herdr" agent focus "$pane" >/dev/null 2>&1
        /usr/bin/open -b "$terminal"
      fi
    ) >/dev/null 2>&1 &
  '';
in
pkgs.writeTextDir "herdr-plugin.toml" ''
  id = "agent-notify"
  name = "Agent notifications"
  version = "0.1.0"
  min_herdr_version = "0.9.5"
  platforms = ["macos"]
  description = "Clickable macOS notifications when an agent finishes, finishes a long task, or needs input."

  [[events]]
  on = "pane.agent_status_changed"
  command = ["${script}"]
''
