{
  pkgs,
  config,
  ...
}:

{
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options = {
      navigate = true;
      light = false;
    };
  };

  programs.git = {
    enable = true;
    package = pkgs.git;
    signing = {
      key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG0VEO5o1ZowITdzAIUqUbAO7zVA2QKrDHkmPFsvtPnV";
      format = "ssh";
      signer = "/Applications/1Password.app/Contents/MacOS/op-ssh-sign";
      signByDefault = true;
    };
    ignores = [
      "**/.claude/settings.local.json"
      ".mc.json"
      ".mcp.json"
      ".vscode"
      ".DS_Store"
      ".superpowers"
      ".tmp"
    ];
    hooks = import ../lib/git-hooks.nix {
      inherit pkgs;
      shimsDir = "${config.home.homeDirectory}/.local/share/mise/shims";
    };
    settings = {
      user = {
        name = "earlgray";
        email = "earlgray283@gmail.com";
      };
      merge.conflictStyle = "zdiff3";
      diff = {
        algorithm = "histogram";
        colorMoved = "default";
      };
      rerere.enabled = true;
      fetch.prune = true;
      pull.rebase = true;
      branch.sort = "-committerdate";
      alias = {
        lo = "log --oneline";
      };
      push = {
        autoSetupRemote = true;
      };
      init = {
        defaultBranch = "main";
      };
      url."ssh://git@github.com/" = {
        insteadOf = "https://github.com/";
      };
    };
  };
}
