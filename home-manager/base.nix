{
  pkgs,
  ...
}:

{
  imports = [
    ./catppuccin.nix
    ./starship.nix
    ./ghostty.nix
    ./aerospace.nix
    ./karabiner.nix
    ./gh.nix
    ./git.nix
    ./zsh.nix
    ./ssh.nix
    ./herdr.nix
    ./ai
    ./opencode.nix
    ./muse.nix
    ./editable-configs.nix
    ./mise.nix
    ./direnv.nix
    ./docker.nix
    ./neovim
  ];

  home = {
    username = "earlgray";
    homeDirectory = "/Users/earlgray";

    # Do not bump without reading the Home Manager release notes.
    stateVersion = "25.11";

    packages = [
      pkgs.nixd # Nix Language Server
      pkgs.nixfmt
    ];
  };

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;
}
