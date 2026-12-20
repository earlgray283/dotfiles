{ config, inputs, ... }:

{
  nix-homebrew = {
    enable = true;
    user = config.system.primaryUser;
    autoMigrate = true;
    # Tap contents come from flake.lock, so `just update-nix` is what moves formula and cask versions.
    mutableTaps = false;
    taps = {
      "homebrew/homebrew-core" = inputs.homebrew-core;
      "homebrew/homebrew-cask" = inputs.homebrew-cask;
      "felixkratz/homebrew-formulae" = inputs.homebrew-formulae;
      "nikitabobko/homebrew-tap" = inputs.homebrew-aerospace;
    };
    trust.taps = [
      "felixkratz/formulae"
      "nikitabobko/tap"
    ];
  };

  homebrew.taps = builtins.attrNames config.nix-homebrew.taps;
}
