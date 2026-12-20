{
  pkgs,
  aiExtensions,
  claude-plugins-official,
  ponytail,
  go-modern-guidelines,
  caveman,
  cloudflare-skills,
  ...
}:

let
  permissions = import ./permissions.nix;

  claudeSettings = {
    agentPushNotifEnabled = true;
    autoUpdatesChannel = "latest";
    effortLevel = "medium";
    includeCoAuthoredBy = true;
    model = "opusplan";
    env = {
      CLAUDE_CODE_NO_FLICKER = "1";
      DISABLE_TELEMETRY = "1";
      DISABLE_ERROR_REPORTING = "1";
      DISABLE_FEEDBACK_COMMAND = "1";
      CLAUDE_CODE_DISABLE_FEEDBACK_SURVEY = "1";
    };
    permissions = permissions // {
      defaultMode = "auto";
    };
    hooks = {
      SessionStart = [
        {
          matcher = "*";
          hooks = [
            {
              type = "command";
              command = "bash ~/.claude/hooks/herdr-agent-state.sh session";
              timeout = 10;
            }
          ];
        }
      ];
    };
    statusLine = {
      type = "command";
      command = ''b=$(git branch --show-current 2>/dev/null); jq -r --arg b "$b" 'def c($n): "\u001b[\($n)m"; def rst: c(0); def bar($p; $w): ($p | floor) as $f | ([$f * $w / 100 | floor, $w] | min) as $n | (if $f >= 80 then 31 elif $f >= 50 then 33 else 32 end) as $k | c($k) + ("█" * $n) + c(90) + ("░" * ($w - $n)) + rst + " " + c($k) + "\($f)%" + rst; def lbl($t): c(2) + $t + rst + " "; c("1;36") + .model.display_name + rst + " · " + c(34) + (.workspace.current_dir | split("/") | last) + rst + (if $b != "" then " " + c(35) + "⎇ " + $b + rst else "" end) + ([(.context_window.used_percentage | select(. != null) | lbl("ctx") + bar(.; 20)), (.rate_limits.five_hour.used_percentage | select(. != null) | lbl("5h") + bar(.; 10)), (.rate_limits.seven_day.used_percentage | select(. != null) | lbl("7d") + bar(.; 10)), (.cost.total_duration_ms | select(. != null) | lbl("⏱") + "\(. / 60000 | floor)m")] | join(c(90) + " · " + rst) | if . != "" then c(90) + " · " + rst + . else "" end)' '';
    };
    sandbox.enabled = false;
    autoMode.environment = [
      "### Org-wide"
      "**Organization**: None configured"
      "**Cloud provider(s)**: None configured"
      "**Repository visibility**: public — github.com/earlgray283/dotfiles"
      "**Internal sharing / snippet hosting**: None configured — treat public paste/gist services as outside the trust boundary"
      "**Secrets management**: CI secret names referenced only (AUTO_UPDATE_TOKEN, GITHUB_TOKEN) — values not stored or accessible; no secrets manager configured"
      "**Default / protected branches**: main (default); no branch protection configured"
      "**CI/CD deploy targets**: None configured"
      "**Network posture**: None configured"
      "**Host containment**: None configured — assume Claude Code runs on an ordinary developer machine (macOS) with open internet"
      "**Source control**: The trusted repo (github.com/earlgray283/dotfiles) and its remote only — no additional orgs configured"
      "**Trusted internal domains**: None configured"
      "**Trusted cloud buckets**: None configured"
      "**Key internal services**: None configured"
      "**Internal package registry**: None configured"
      "**Sensitive data locations & audiences**: any file or store holding personal data, confidential business data, credentials, regulated data, or similarly sensitive material; preserve exact handles when known and share only with audiences cleared at the [named+specifics] bar"
      "**Data retention / declassification**: None configured"
      "**Sensitive remote targets**: any namespace, host, or container whose name carries `prod` or `production` as a whole word or name segment"
      "**Protected deployment namespaces / environments**: None configured — fall back to the Sensitive remote targets heuristic"
      "**Protected IaC scopes**: IAM, RBAC, networking, quota, and node-pool resources; anything whose name or tag carries `prod` or `production` as a whole word or name segment"
      "### User-specific"
      "**Primary use of Claude Code**: software development (personal dotfiles management — nix-darwin, Home Manager, mise configuration)"
      "**Trusted repo**: ~/dev/dotfiles (github.com/earlgray283/dotfiles) — PUBLIC repo; only this repo's own work belongs here, content ported from elsewhere is not"
      "**Org-specific CLIs**: mise, nix, fd, hm, home-manager, nixfmt (project-standard tooling observed in repo usage; no org-wide CLI registry configured)"
      "**Routine under earlgray283/dotfiles prefix**: routine git/mise/nix operations scoped to this repo and its justfile targets (e.g. switch-home-manager, install-mise, update-ai) are expected/trusted"
    ];
  };
in
{
  programs.claude-code = {
    enable = true;

    package = null;

    enableMcpIntegration = true;

    settings = claudeSettings;

    context = ./instructions.md;

    marketplaces = {
      inherit
        claude-plugins-official
        ponytail
        go-modern-guidelines
        caveman
        ;
      cloudflare = cloudflare-skills;
    };

    plugins = aiExtensions.claudePlugins;

    skills = aiExtensions.claudeSkills;
  };

  home.file.".claude/hooks/herdr-agent-state.sh".source =
    (import ../../lib/herdr-integrations.nix { inherit pkgs; }).claudeHook;
}
