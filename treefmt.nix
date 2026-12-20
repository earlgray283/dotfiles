# Formatter configuration for `nix fmt` and the `formatting` flake check.
{
  projectRootFile = "flake.nix";

  programs = {
    nixfmt.enable = true;
    stylua.enable = true; # home-manager/neovim/config
    taplo.enable = true; # config.toml
    yamlfmt = {
      enable = true; # .github/workflows
      # Without this yamlfmt collapses the blank lines between workflow steps,
      # which is most of what makes them readable.
      settings.formatter.retain_line_breaks_single = true;
    };
  };

  settings.global.excludes = [
    "flake.lock"
    "*.md"
  ];
}
