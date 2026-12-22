{
  config,
  pkgs,
  lib,
  cfg,
  ipkgs,
  ...
}:
{
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_MONETARY = "en_US.UTF-8";
    };
    extraLocales = [
      "en_US.UTF-8/UTF-8"
      "ru_RU.UTF-8/UTF-8"
    ];
  };

  programs = {
    bat.enable = true;
    htop.enable = true;
    nix-index = {
      enable = true;
      enableBashIntegration = true;
      enableZshIntegration = true;
    };
    bash = {
      enable = true;
      vteIntegration = true;
      undistractMe = {
        enable = true;
        timeout = 20;
      };
    };
    zsh = {
      enable = true;
      histFile = "$HOME/.local/state/.zsh_history";
      histSize = 9999999;
      vteIntegration = true;
      enableCompletion = true;
      enableBashCompletion = true;
      enableGlobalCompInit = true;
      autosuggestions = {
        enable = true;
        async = true;
        highlightStyle = "fg=magenta";
        strategy = [
          "history"
          "completion"
        ];
      };
      syntaxHighlighting = {
        enable = true;
        highlighters = [
          "main"
          "brackets"
          "pattern"
          "regexp"
          "cursor"
          "root"
          "line"
        ];
        styles = {
          alias = "fg=green,underline";
          builtin = "fg=blue";
          function = "fg=blue,underline";
          comment = "none";
        };
      };
      ohMyZsh = {
        enable = true;
        cacheDir = "$HOME/.cache/oh-my-zsh";
        plugins = [
          # "git"
          # "sudo"
          # "thefuck" # binary needs to be installed
          "extract"
          "universalarchive"
          "command-not-found"
          "gh"
          "ipfs"
        ];
        theme = "agnoster";
      };
    };
    git = {
      enable = true;
      package = pkgs.gitFull;
      lfs = {
        enable = true;
        enablePureSSHTransfer = true;
      };
    };
    nh = {
      enable = true;
      flake = cfg.flakepath;
    };
  };

  environment.variables = {
    NH_OS_FLAKE = "${config.programs.nh.flake}#${config.networking.hostName}";
    NH_PRESERVE_ENV = 1;
    NH_SHOW_ACTIVATION_LOGS = 1;
  };

  services = {
    locate = {
      enable = true;
      package = pkgs.mlocate;
    };
  };

  environment = {
    systemPackages =
      (with pkgs; [
        trash-cli

        jq
        pstree
        killall
        file
        hw-probe
        zip
        unzip
        procs
        procfd
        parted
        lsof

        sysstat
        fio
        sbctl
        lm_sensors
        usbutils
        pciutils
        smartmontools

        age
        git-agecrypt
        age-plugin-yubikey

        nixfmt

        nix-prefetch
        nix-prefetch-git
        nix-prefetch-github
        nix-output-monitor

        nix-diff
        nix-tree

        ripgrep
        ripgrep-all
      ])
      ++ (with ipkgs; [ disko ]);

    profiles = lib.mkForce [
      # "$HOME/.nix-profile"
      # "\${XDG_STATE_HOME}/nix/profile"
      "$HOME/.local/state/nix/profile"
      "/etc/profiles/per-user/$USER"
      # "/nix/var/nix/profiles/default"  # ?????
      "/run/current-system/sw"
    ];
  };

  age = {
    ageBin = "PATH=$PATH:${lib.makeBinPath [ pkgs.age-plugin-yubikey ]} ${pkgs.age}/bin/age";
    secrets = {
      "nix-access-tokens" = {
        owner = cfg.username;
        mode = "0400";
      };
      "nix-netrc" = {
        owner = cfg.username;
        mode = "0400";
      };
    };
  };

  nixpkgs.hostPlatform = cfg.system;

  nix = {
    channel.enable = false;
    optimise = {
      automatic = true;
      dates = "weekly";
    };
    settings = {
      auto-allocate-uids = true;
      netrc-file = config.age.secrets."nix-netrc".path;
      use-xdg-base-directories = true;
      # pure-eval = true;  # breaks certain nix-related programs, that use e.g. nix-env -f <nixpkgs> --nix-path nixpkgs=/path/to/worktree ...

      # fallback = true; # build locally if fetch failed
      builders-use-substitutes = true; # allow remote builders use their own substitutes
      # always-allow-substitutes = true; # ignore `allowSubstitutes = false;` in ca-derivations
      # keep-build-log = true; # default
      # keep-derivations = true; # default # keep inputs
      # keep-failed = false; # default # keep builder tmp dirs
      keep-going = true; # keep buildiing until there's anything to
      keep-outputs = true; # default # keeps outputs, but also downloaded tarballs... testing

      # http2 = false;
      connect-timeout = 5;
      download-attempts = 2;
      stalled-download-timeout = 15; # instead of 300
      experimental-features = [
        "nix-command"
        "flakes"
        "auto-allocate-uids"
        "ca-derivations"
        "cgroups"
        "fetch-closure"
        "fetch-tree"
        "git-hashing"
      ];
      trusted-users = [
        "root"
        cfg.username
      ];
    };
    extraOptions = ''
      !include ${config.age.secrets."nix-access-tokens".path}
    '';
  };

  security = {
    pki.certificateFiles = [ ../../resources/certificates/root-ca.crt ];
    sudo = {
      enable = true;
      wheelNeedsPassword = true;
    };
    wrappers = {
      # su.enable = false;
      ping = {
        owner = "root";
        group = "root";
        capabilities = "cap_net_raw+ep";
        source = "${pkgs.iputils.out}/bin/ping";
      };
      btop = {
        owner = "root";
        group = "root";
        capabilities = "cap_perfmon=+ep cap_dac_read_search=+ep";
        source = "${pkgs.btop.out}/bin/btop";
      };
    };
  };

  boot = {
    tmp.cleanOnBoot = true;
    kernelPackages = pkgs.linuxPackages_latest;
  };
}
