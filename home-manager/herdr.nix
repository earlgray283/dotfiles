{
  config,
  lib,
  pkgs,
  ...
}:

let
  silentSound = import ../lib/herdr-silent-sound.nix { inherit pkgs; };
  notifyPlugin = import ../lib/herdr-notify.nix { inherit pkgs; };
in
{
  # Linked from the store path so a rebuilt plugin is re-registered on switch.
  home.activation.herdrNotifyPlugin = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run ${config.programs.herdr.package}/bin/herdr plugin link ${notifyPlugin} >/dev/null || true
  '';

  programs.herdr = {
    enable = true;

    settings = {
      onboarding = false;

      terminal = {
        default_shell = "/bin/zsh";
        shell_mode = "auto";
        new_cwd = "follow";
      };

      # herdr ships no Frappe flavor, but its custom tokens are named after the
      # Catppuccin palette, so Frappe is reachable by overriding Mocha's.
      theme = {
        name = "catppuccin";
        custom = {
          accent = "#81c8be";
          panel_bg = "#292c3c";
          surface0 = "#414559";
          surface1 = "#51576d";
          overlay0 = "#737994";
          overlay1 = "#838ba7";
          text = "#c6d0f5";
          subtext0 = "#a5adce";
          mauve = "#ca9ee6";
          green = "#a6d189";
          yellow = "#e5c890";
          red = "#e78284";
          blue = "#8caaee";
          teal = "#81c8be";
          peach = "#ef9f76";
        };
      };

      ui = {
        sidebar_width = 22;

        # One line per space instead of the default icon+name / branch+status
        # stack, which halves the list height. Agents keep their two-row layout.
        sidebar.spaces.rows = [
          [
            "state_icon"
            "workspace"
            "branch"
            "git_status"
          ]
        ];

        # herdr already tracks every agent's done/blocked state, so the
        # agent-notify plugin (lib/herdr-notify.nix) covers Claude and
        # opencode alike; built-in delivery would duplicate it.
        toast.delivery = "off";

        sound.done_path = "${silentSound}";
      };

      keys = {
        prefix = "ctrl+a";
        split_vertical = [
          "prefix+|"
          "prefix+shift+backslash"
          "prefix+backslash"
          "prefix+v"
        ];
        split_horizontal = [ "prefix+minus" ];
        detach = [
          "prefix+d"
          "prefix+q"
        ];
      };
    };
  };
}
