{
  description = "My NixOS configuration with integrated home-manager";

  inputs = {
    # nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    nixpkgs.url = "github:NixOS/nixpkgs/cbad8f115b9871f0bf1b5fa494726099056702eb";

    templates.url = "github:NixOS/templates";

    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    systems.url = "github:nix-systems/default";

    flake-utils = {
      url = "github:numtide/flake-utils";
      inputs.systems.follows = "systems";
    };

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    # nix-vscode-extensions = {
    #   url = "github:nix-community/nix-vscode-extensions";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   # inputs.flake-utils.follows = "flake-utils";
    # };

    nix4vscode = {
      url = "github:nix-community/nix4vscode";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
      };
    };

    agenix = {
      url = "github:ryantm/agenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    flake-compat.url = "github:NixOS/flake-compat";

    gitignore = {
      url = "github:hercules-ci/gitignore.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # pre-commit-hooks = {
    #   url = "github:cachix/pre-commit-hooks.nix";
    #   inputs = {
    #     nixpkgs.follows = "nixpkgs";
    #     gitignore.follows = "gitignore";
    #     flake-compat.follows = "flake-compat";
    #   };
    # };

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # agenix-rekey = {
    #   url = "github:oddlama/agenix-rekey";
    #   inputs = {
    #     nixpkgs.follows = "nixpkgs";
    #     flake-parts.follows = "flake-parts";
    #     pre-commit-hooks.follows = "pre-commit-hooks";
    #     treefmt-nix.follows = "treefmt-nix";
    #   };
    # };

    nur = {
      url = "github:nix-community/NUR";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.flake-parts.follows = "flake-parts";
    };

    stylix = {
      url = "github:nix-community/stylix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
        systems.follows = "systems";
        nur.follows = "nur";
      };
    };

    # anyrun = {
    #   url = "github:anyrun-org/anyrun";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # sops-nix = {
    #   url = "github:Mic92/sops-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    disko = {
      url = "github:nix-community/disko/latest";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # zen-browser = {
    #   url = "github:0xc000022070/zen-browser-flake/beta";
    #   inputs = {
    #     nixpkgs.follows = "nixpkgs";
    #     home-manager.follows = "home-manager";
    #   };
    # };;

    # git-hooks = {
    #   url = "github:cachix/git-hooks.nix";
    #   inputs = {
    #     nixpkgs.follows = "nixpkgs";
    #     flake-compat.follows = "flake-compat";
    #   };
    # };

    # ayugram-desktop = {
    #   url = "github:ndfined-crp/ayugram-desktop";
    #   inputs.nixpkgs.follows = "nixpkgs";
    # };

    # codex-cli = {
    #   url = "github:sadjow/codex-cli-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   inputs.flake-utils.follows = "flake-utils";
    # };

    # claude-code = {
    #   url = "github:sadjow/claude-code-nix";
    #   inputs.nixpkgs.follows = "nixpkgs";
    #   # inputs.flake-utils.follows = "flake-utils";
    # };

    llm-agents = {
      url = "github:numtide/llm-agents.nix";
      # url = "github:abkein/llm-agents.nix/codex_177";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        systems.follows = "systems";
        flake-parts.follows = "flake-parts";
      };
    };

    nix-init = {
      url = "github:nix-community/nix-init";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        treefmt-nix.follows = "treefmt-nix";
        flake-parts.follows = "flake-parts";
      };
    };

    litefind = {
      url = "github:recursiveascent/litefind";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    waybar = {
      url = "github:Alexays/Waybar";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-compat.follows = "flake-compat";
      };
    };

    pre-commit = {
      url = "github:cachix/git-hooks.nix";
      inputs = {
        flake-compat.follows = "flake-compat";
        nixpkgs.follows = "nixpkgs";
      };
    };

    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        pre-commit.follows = "pre-commit";
      };
    };

    mineru = {
      url = "github:abkein/mineru.nix";
      inputs = {
        nixpkgs.follows = "nixpkgs";
        flake-parts.follows = "flake-parts";
      };
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    let
      lib = nixpkgs.lib;
      mylib = import ./mylib { inherit lib; };
      _ipkgs =
        system:
        with inputs;
        {
          agenix = agenix.packages.${system}.default;
          codex = llm-agents.packages.${system}.codex;
          chatgpt = llm-agents.packages.${system}.chatgpt;
          nix-init = nix-init.packages.${system}.nix-init;
          litefind = litefind.packages.${system}.default;
          disko = disko.packages.${system}.disko;
          waybar = waybar.packages.${system}.waybar;
        }
        // mineru.packages.${system};
    in
    {
      overlays.default = import ./pkgs/overlay.nix;
      nixosConfigurations = {
        jeta =
          let
            cfg = rec {
              system = "x86_64-linux";
              hostname = "jeta";
              username = "kein";
              userhome = "/home/${username}";
              uid = 1000;
              xdg.runtimeDir = "\${XDG_RUNTIME_DIR:-/run/user/${toString uid}}";
              flakepath = "${userhome}/nixos-configuration";
            };
            ipkgs = _ipkgs cfg.system;
            specialArgs = { inherit ipkgs cfg mylib; };
          in
          lib.nixosSystem {
            inherit (cfg) system;
            inherit specialArgs;
            modules =
              (with inputs; [
                nur.modules.nixos.default
                home-manager.nixosModules.home-manager
                disko.nixosModules.disko
                agenix.nixosModules.default
                stylix.nixosModules.stylix
                lanzaboote.nixosModules.lanzaboote
              ])
              ++ [
                ./hosts/jeta
                {
                  nixpkgs = {
                    config = {
                      allowUnfree = true;
                      rocmSupport = true;
                      warnUndeclaredOptions = true;
                      permittedInsecurePackages = [
                        "firefox-esr-140-bin-unwrapped-140.17.0esr" # for zotero
                      ];
                    };
                    overlays =
                      (with inputs; [
                        nix4vscode.overlays.forVscode
                        nur.overlays.default
                      ])
                      ++ [ self.overlays.default ];
                  };
                  environment.systemPackages = with ipkgs; [ agenix ];
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    backupFileExtension = "hm-backup";
                    overwriteBackup = true;
                    sharedModules = with inputs; [
                      agenix.homeManagerModules.default
                      mineru.homeModules.default
                    ];
                    users = {
                      "${cfg.username}" = ./hosts/jeta/home-manager.nix;
                    };
                    extraSpecialArgs = specialArgs;
                  };
                }
              ];
          };
        topc =
          let
            cfg = rec {
              system = "x86_64-linux";
              hostname = "topc";
              username = "kein";
              userhome = "/home/${username}";
              uid = 1000;
              xdg.runtimeDir = "\${XDG_RUNTIME_DIR:-/run/user/${toString uid}}";
              flakepath = "${userhome}/nixos-configuration";
            };
            ipkgs = _ipkgs cfg.system;
            specialArgs = { inherit ipkgs cfg mylib; };
          in
          lib.nixosSystem {
            inherit (cfg) system;
            inherit specialArgs;
            modules =
              (with inputs; [
                home-manager.nixosModules.home-manager
                disko.nixosModules.disko
                agenix.nixosModules.default
                lanzaboote.nixosModules.lanzaboote
                mineru.nixosModules.default
              ])
              ++ [
                ./hosts/topc
                {
                  nixpkgs = {
                    config = {
                      allowUnfree = true;
                      rocmSupport = true;
                      warnUndeclaredOptions = true;
                      # permittedInsecurePackages = [ ];
                    };
                    overlays = [ self.overlays.default ];
                  };
                  environment.systemPackages = with ipkgs; [ agenix ];
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    backupFileExtension = "hm-backup";
                    overwriteBackup = true;
                    sharedModules = with inputs; [
                      agenix.homeManagerModules.default
                      mineru.homeModules.default
                    ];
                    users = {
                      "${cfg.username}" = ./hosts/topc/home-manager.nix;
                    };
                    extraSpecialArgs = specialArgs;
                  };
                }
              ];
          };
        yun =
          let
            cfg = rec {
              system = "x86_64-linux";
              hostname = "yun";
              username = "kein";
              userhome = "/home/${username}";
              uid = 1000;
              xdg.runtimeDir = "\${XDG_RUNTIME_DIR:-/run/user/${toString uid}}";
              flakepath = "${userhome}/nixos-configuration";
            };
            ipkgs = _ipkgs cfg.system;
            specialArgs = { inherit ipkgs cfg mylib; };
          in
          lib.nixosSystem {
            inherit (cfg) system;
            inherit specialArgs;
            modules =
              (with inputs; [
                home-manager.nixosModules.home-manager
                disko.nixosModules.disko
                agenix.nixosModules.default
              ])
              ++ [
                ./hosts/yun
                {
                  nixpkgs = {
                    overlays = [ self.overlays.default ];
                  };
                  environment.systemPackages = with ipkgs; [ agenix ];
                  home-manager = {
                    useGlobalPkgs = true;
                    useUserPackages = true;
                    backupFileExtension = "hm-backup";
                    overwriteBackup = true;
                    sharedModules = with inputs; [ agenix.homeManagerModules.default ];
                    users = {
                      "${cfg.username}" = ./hosts/yun/home-manager.nix;
                    };
                    extraSpecialArgs = specialArgs;
                  };
                }
              ];
          };
      };
      templates = inputs.templates.templates // {
        common-conf = {
          path = ./templates/common;
          description = "Template with common tool configuration";
        };
        python-conf = {
          path = ./templates/python;
          description = "Python project template with tool configuration";
        };
        cpp-conf = {
          path = ./templates/cpp;
          description = "C++ project template with tool configuration";
        };
      };
    }
    // (inputs.flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ self.overlays.default ];
        };
        treefmtEval = (inputs.treefmt-nix.lib.evalModule pkgs ./treefmt.nix).config.build;
      in
      {
        # for `nix fmt`
        formatter = treefmtEval.wrapper;
        # for `nix flake check`
        # checks = {
        #   formatting = treefmtEval.check self;
        # };
        packages = {
          inherit (pkgs)
            keepassxc-proxy-client
            jsonc-parser
            crossrefapi
            lammps-logfile
            mdref
            tolaria
            ;
          # my-mathematica = import ./pkgs/my-mathematica.nix { inherit pkgs; };
        }
        // (_ipkgs system);

        devShells = import ./shells { inherit nixpkgs system mylib; };
      }
    ));
}
