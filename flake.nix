{
  description = "nix-darwin, home-manager flake";

  nixConfig = {
    extra-substituters = [
      "https://earlgray.cachix.org"
      "https://nix-community.cachix.org"
    ];
    extra-trusted-public-keys = [
      "earlgray.cachix.org-1:nPH/5e9Boe2TqskXQkrRLmRVJIsVIhQkPhxOghlm0v4="
      "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
    ];
  };

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nix-homebrew.url = "github:zhaofengli/nix-homebrew";

    homebrew-core = {
      url = "github:homebrew/homebrew-core";
      flake = false;
    };

    homebrew-cask = {
      url = "github:homebrew/homebrew-cask";
      flake = false;
    };

    homebrew-formulae = {
      url = "github:FelixKratz/homebrew-formulae";
      flake = false;
    };

    homebrew-aerospace = {
      url = "github:nikitabobko/homebrew-tap";
      flake = false;
    };

    catppuccin = {
      url = "github:catppuccin/nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    anthropic-skills = {
      url = "github:anthropics/skills";
      flake = false;
    };

    superpowers-skills = {
      url = "github:obra/superpowers";
      flake = false;
    };

    claude-plugins-official = {
      url = "github:anthropics/claude-plugins-official";
      flake = false;
    };

    google-skills = {
      url = "github:google/skills";
      flake = false;
    };

    github-skills = {
      url = "github:github/awesome-copilot";
      flake = false;
    };

    shadcn-ui = {
      url = "github:shadcn-ui/ui";
      flake = false;
    };

    just-src = {
      url = "github:casey/just";
      flake = false;
    };

    ponytail = {
      url = "github:DietrichGebert/ponytail";
      flake = false;
    };

    go-modern-guidelines = {
      url = "github:JetBrains/go-modern-guidelines";
      flake = false;
    };

    caveman = {
      url = "github:JuliusBrussee/caveman";
      flake = false;
    };

    cloudflare-skills = {
      url = "github:cloudflare/skills";
      flake = false;
    };

    openai-plugins = {
      url = "github:openai/plugins";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      nix-darwin,
      nixpkgs,
      home-manager,
      nix-index-database,
      nix-homebrew,
      catppuccin,
      treefmt-nix,
      ...
    }:
    let
      system = "aarch64-darwin";

      treefmtEval = treefmt-nix.lib.evalModule pkgs ./treefmt.nix;

      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };
    in
    {
      # `nix fmt`
      formatter.${system} = treefmtEval.config.build.wrapper;

      # Pins the tools CI invokes to this flake's nixpkgs.
      packages.${system} = {
        inherit (import ./lib/official-ai-installers.nix { inherit pkgs; })
          antigravity-cli-installer
          claude-code-installer
          codex-installer
          muse-code-installer
          opencode-installer
          ;
        # CI runs the justfile recipes rather than duplicating the commands.
        inherit (pkgs) deadnix just;
      };

      # `nix flake check`. The configurations themselves are built in CI rather
      # than here, so that a plain `nix flake check` stays cheap.
      checks.${system}.formatting = treefmtEval.config.build.check self;

      # Build darwin flake using:
      # $ darwin-rebuild build --flake .#makabeee-macbook-pro
      darwinConfigurations."makabeee-macbook-pro" = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs; };
        modules = [
          nix-homebrew.darwinModules.nix-homebrew
          ./nix-darwin/configuration.nix
          ./nix-darwin/homebrew-taps.nix
          {
            # NixOS/nix-installer owns nix, its daemon and /etc/nix/nix.conf.
            nix.enable = false;

            # Set Git commit hash for darwin-version.
            system.configurationRevision = self.rev or self.dirtyRev or null;

            # The platform the configuration will be used on.
            nixpkgs.hostPlatform = "aarch64-darwin";
          }
        ];
      };

      homeConfigurations."earlgray" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        modules = [
          ./home-manager/base.nix
          nix-index-database.homeModules.default
          catppuccin.homeModules.catppuccin
        ];
        extraSpecialArgs = {
          inherit (inputs)
            anthropic-skills
            superpowers-skills
            claude-plugins-official
            google-skills
            github-skills
            shadcn-ui
            just-src
            ponytail
            go-modern-guidelines
            caveman
            cloudflare-skills
            openai-plugins
            ;
        };
      };
    };
}
