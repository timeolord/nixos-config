{
  description = "Flake(s) for all my computers";

  inputs = {
    hyprland.url = "github:hyprwm/Hyprland/v0.57.2";
    hyprland-plugins = {
      url = "github:hyprwm/hyprland-plugins";
      inputs.hyprland.follows = "hyprland";
    };
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    zig-overlay = {
      url = "github:mitchellh/zig-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    haskell-nix.url = "github:input-output-hk/haskell.nix";
    codex = {
      url = "github:sadjow/codex-cli-nix";
    };
    # tracks claude code releases faster than nixpkgs, just wraps the official binary
    claude-code = {
      url = "github:sadjow/claude-code-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    emacs-overlay = {
      url = "github:nix-community/emacs-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # not packaged anywhere, home/emacs builds it to wrap org table cells
    org-table-wrap = {
      url = "github:benthamite/org-table-wrap";
      flake = false;
    };
    # not packaged anywhere, home/tidal.nix builds it for tidal completion in emacs
    tidal-completion = {
      url = "git+https://codeberg.org/pulu/tidal-completion.el";
      flake = false;
    };
    # agent skill, linked into claude and codex by skills/default.nix
    icm-architect = {
      url = "github:RinDig/icm-architect";
      flake = false;
    };
    godsays-flake = {
      url = "github:timeolord/godsays-haskell";
      # url = "path:/home/melk-pc/haskell/godsays";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixos-generators = {
      url = "github:nix-community/nixos-generators";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      emacs-overlay,
      godsays-flake,
      nixos-generators,
      sops-nix,
      ...
    }:
    let
      system = "x86_64-linux";
      rust_pkgs = import nixpkgs {
        inherit system;
        overlays = [ inputs.rust-overlay.overlays.default ];
      };
      haskell_pkgs = inputs.haskell-nix.legacyPackages.${system}.haskell-nix;
      overlays = [
        emacs-overlay.overlays.default
        godsays-flake.overlays.${system}.default
        (final: prev: {
          anki = prev.anki.overrideAttrs (old: {
            nativeBuildInputs = old.nativeBuildInputs ++ [ final.pkg-config ];
            buildInputs = old.buildInputs ++ [ final.zstd ];
            env = old.env // {
              UV_FIND_LINKS = final.symlinkJoin {
                name = "anki-build-wheels";
                paths = [ old.env.UV_FIND_LINKS final.python3Packages.tomlkit.dist ];
              };
            };
          });
          aw-qt = prev.aw-qt.overridePythonAttrs (_: {
            # the wrapper needs separate arguments instead of one string
            makeWrapperArgs = [ "--suffix" "PATH" ":" (final.lib.makeBinPath [ final.xdg-utils ]) ];
          });
          pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
            (python_final: python_prev: {
              # activitywatch still needs peewee 3
              aw-core = python_prev.aw-core.override {
                peewee = python_prev.peewee.overridePythonAttrs (_: {
                  version = "3.18.3";
                  src = final.fetchFromGitHub {
                    owner = "coleifer";
                    repo = "peewee";
                    tag = "3.18.3";
                    hash = "sha256-gMoU6YQMlEfL6onRAA/8v/08Je2jeLoZ3zw+2n1fmw4=";
                  };
                });
              };
            })
          ];
        })
      ];
      userNames = [
        "melktogo"
        "melk-pc"
        "melk-lab"
	"melkmobile"
      ];
      generateSystem =
        { userName, include-hardware }:
        let
          arguments = { inherit inputs userName; };
          user-module = ./hosts/${userName};
          hardware-module = ./hosts/${userName}/hardware.nix;
        in
        {
          inherit system;
          specialArgs = arguments;
          modules = [
            { nixpkgs = { inherit overlays; }; }
            ./system/config.nix
            ./tools
            inputs.stylix.nixosModules.stylix
            ./styles
            ./desktop/hyprland.nix
            user-module
            home-manager.nixosModules.home-manager
            {
              home-manager.extraSpecialArgs = arguments;
              home-manager.backupFileExtension = "backup";
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.users.${userName} = (import ./home);
            }
            sops-nix.nixosModules.sops
          ]
          ++ (if include-hardware then [ hardware-module ] else [ ]);
        };
      configurations = builtins.listToAttrs (
        map (userName: {
          name = userName;
          value = nixpkgs.lib.nixosSystem (generateSystem {
            inherit userName;
            include-hardware = true;
          });
        }) userNames
      );
      isos = builtins.listToAttrs (
        map (userName: {
          name = userName + "-iso";
          value = nixos-generators.nixosGenerate (
            (generateSystem {
              inherit userName;
              include-hardware = false;
            })
            // {
              format = "install-iso";
            }
          );
        }) userNames
      );
    in
    {
      packages.x86_64-linux = isos // {
        rust-nightly = rust_pkgs.rust-bin.selectLatestNightlyWith (
          toolchain: toolchain.default.override { extensions = [ "rust-src" ]; }
        );
        zig-nightly = inputs.zig-overlay.packages.${system}.master;
        ghc-development = haskell_pkgs.compiler.${haskell_pkgs.resolve-compiler-name "ghc915"};
        codex-latest = inputs.codex.packages.${system}.default;
      };
      nixosConfigurations = configurations // {
        melk-vm = nixpkgs.lib.nixosSystem (generateSystem {
          userName = "melk-vm";
          include-hardware = true;
        });
        # skips the shared layers, which hold personal settings and secrets
        melk-parents = nixpkgs.lib.nixosSystem {
          specialArgs.userName = "melk-parents";
          modules = [
            ./hosts/melk-parents
            ./hosts/melk-parents/hardware.nix
          ];
        };
      };
    };
}
