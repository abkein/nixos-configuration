# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  config,
  pkgs,
  mylib,
  cfg,
  ...
}:
{
  system.stateVersion = "24.11";
  imports = [
    ../../universal/system-modules/user.nix
    ./hardware-configuration.nix
    ./system-modules
    ../../universal/system-modules/core.nix
    ../../universal/system-modules/zram.nix
    ../../universal/system-modules/ssd.nix
    ../../devices/disk-samsung-9100-pro.nix
  ];

  age = {
    identityPaths = [
      "/root/keys/actual_age_root.key"
      "${cfg.flakepath}/secrets/yubikey-identity.pub"
    ];
    secrets = mylib.loadAgenixRules ./secrets/agenix-rules.nix;
  };

  time.timeZone = "Europe/Moscow";

  # Select internationalisation properties.
  # i18n = {
  #   inputMethod = {
  #     enable = true;
  #     enableGtk3 = true;
  #     type = "ibus";
  #     ibus = {
  #       engines = with pkgs.ibus-engines; [
  #         (typing-booster.override {
  #           langs = [
  #             "ru-ru"
  #             "en-us-large"
  #           ];
  #         })
  #       ];
  #       waylandFrontend = true;
  #     };
  #   };
  # };
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  services = {
    udisks2.enable = true;
    # FNIRSI FNB-58
    udev.extraRules = ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="0038", GROUP="users", MODE="0660"
    '';
    tumbler.enable = true;
    blueman.enable = true;
    gvfs.enable = true;
    homed.enable = true;
    avahi = {
      # For printing, but it's here because it's network-related
      # and putting it in networking module would've been amigious
      enable = true;
      nssmdns4 = true;
      openFirewall = true;
    };
    pipewire = {
      enable = true;
      audio.enable = true;
      wireplumber = {
        enable = true;
      };
      pulse.enable = true;
      alsa.enable = true;
      # jack.enable = true;
    };
    xserver.xkb = {
      model = "pc105";
      layout = "us";
      options = "grp:alt_shift_toggle, compose:ralt, lv3:menu_switch";
    };
    kmscon = {
      enable = true;
      useXkbConfig = true;
      config = {
        hwaccel = true;
      };
    };
  };

  # Probably `Ctrl,+`, `Ctrl,-` would work.
  stylix.targets.kmscon.fonts.override.sizes.terminal = 14;

  programs = {
    yubikey-touch-detector = {
      enable = true;
      # verbose = true;
    };
    yubikey-manager.enable = true;
    # nix-ld = {
    #   enable = true;
    # };
    thunar = {
      enable = true;
      plugins = with pkgs; [
        thunar-volman
        thunar-vcs-plugin
        thunar-archive-plugin
        thunar-media-tags-plugin
      ];
    };
  };

  users = {
    groups = {
      # Avahi's upstream DBus policy references this group. Keeping it empty
      # avoids dbus-broker warnings without granting extra SetHostName access.
      netdev = { };
      plugdev = { };
    };
    users."${cfg.username}" = {
      extraGroups = [
        "networkmanager"
        "scanner"
        "lp"
      ];
      # packages = with pkgs; [ ];
    };
  };

  security = {
    virtualisation.flushL1DataCache = "always";
    # soteria.enable = true;
    # protectKernelImage = true; # test
    chromiumSuidSandbox.enable = true;

    rtkit.enable = true; # At least needed by PipeWire
    polkit = {
      enable = true;
      enablePkexecWrapper = true;
    };
    pam.p11.enable = true;
  };

  systemd = {
    enableStrictShellChecks = true;
    oomd = {
      enable = true;
      enableUserSlices = true;
      enableSystemSlice = true;
      enableRootSlice = false;
    };

    slices = {
      "-".sliceConfig = {
        ManagedOOMSwap = "kill";
      };

      "user".sliceConfig = {
        ManagedOOMMemoryPressureLimit = "50%";
        ManagedOOMMemoryPressureDurationSec = "10s";
      };
    };

    services.nix-daemon = {
      serviceConfig = {
        MemoryHigh = "16G";
        MemoryMax = "20G";
      };
      environment =
        let
          proxy = "socks5h://127.0.0.1:1081";
          no_proxy = "127.0.0.1,localhost,::1";
        in
        {
          HTTP_PROXY = proxy;
          HTTPS_PROXY = proxy;
          SOCKS_PROXY = proxy;
          ALL_PROXY = proxy;

          http_proxy = proxy;
          https_proxy = proxy;
          socks_proxy = proxy;
          all_proxy = proxy;

          NO_PROXY = no_proxy;
          no_proxy = no_proxy;
        };
    };
  };

  environment = {
    systemPackages = with pkgs; [
      clinfo
      vulkan-tools
      drm_info
      v4l-utils # edid-decode
      rocmPackages.rocminfo
      dmidecode

      # cdrtools # mkisofs

      pinentry-all
      usbutils

      evtest
      acpi
      acpitool
      libinput
      brightnessctl

      gparted-full
      smartmontools

      iw
      linuxPackages_latest.tmon
      linuxPackages_latest.cpupower
      linuxPackages_latest.turbostat

      # onlykey-cli  # insecure because of ecdsa package
      # onlykey-rebuilt
      # onlykey

      pcsc-tools
      opensc

      yubico-piv-tool
      yubioath-flutter
    ];
  };

  fonts = {
    enableDefaultPackages = true;
    packages = with pkgs; [
      nerd-fonts.jetbrains-mono
      nerd-fonts.symbols-only
      noto-fonts
      nerd-fonts.martian-mono
      martian-mono
      # noto-fonts-lgc-plus
      noto-fonts-cjk-sans
      # noto-fonts-cjk-sans
      # noto-fonts-cjk-serif
      noto-fonts-color-emoji
      lmodern
      # powerline-fonts
      # powerline-symbols
      corefonts
      # vista-fonts
      cm_unicode
      # font-bh-type1
    ];
    # ++ builtins.filter lib.attrsets.isDerivation (builtins.attrValues pkgs.nerd-fonts);

    fontDir = {
      enable = true;
      decompressFonts = true;
    };

    fontconfig = {
      enable = true;
      useEmbeddedBitmaps = true;
      allowType1 = true;
      defaultFonts = {
        serif = [
          "Noto Serif"
          "Symbols Nerd Font"
          # "DejaVu Serif"
        ];
        sansSerif = [
          "Noto Sans Serif"
          "Symbols Nerd Font"
          # "DejaVu Sans"
        ];
        monospace = [
          "Noto Sans Mono"
          "Symbols Nerd Font"
          # "DejaVu Sans Mono"
          # "JetBrainsMono Nerd Font"
        ];
        emoji = [
          "Noto Color Emoji"
          "Symbols Nerd Font"
        ];
      };
    };
  };

  programs.ssh.knownHosts."192.168.0.100".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINyqo9behqsziwu5TPBftihfrxVDmPoN1UYwD5UZIaMV";

  nix = {
    distributedBuilds = true;
    buildMachines = [
      {
        hostName = "192.168.0.100";
        protocol = "ssh-ng";
        sshUser = "nix-ssh";
        sshKey = config.age.secrets.topc-builder.path;
        system = "x86_64-linux";
        maxJobs = 4;
        supportedFeatures = [ "big-parallel" ];
      }
    ];
    settings = {
      substituters = [
        "https://mirror.yandex.ru/nixos?priority=30"
        # "https://ayugram-desktop.cachix.org?priority=40"
        "https://cache.nixos.org?priority=50"
        "https://nix-community.cachix.org?priority=60"
        "https://cache.numtide.com?priority=70"
        # "https://anyrun.cachix.org"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
        # "ayugram-desktop.cachix.org:AZ5EqHrJsAKL5YkZYLPEsb1FdD9QlypUwQ0REcJftgA="
        # "anyrun.cachix.org-1:pqBobmOjI7nKlsUMV25u9QHa9btJK65/C8vnO3p346s="
      ];
      extra-substituters = [ "http://192.168.0.100:5000?priority=10" ];
      extra-trusted-public-keys = [ "topc-1:eEz1crbwgQmKJer418crLyNQWkeZx50eSsdBqCQMPv8=" ];
    };
  };

  hardware = {
    gpgSmartcards.enable = true;
    onlykey.enable = true;
    usb-modeswitch.enable = true;
    bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings = {
        General = {
          PairableTimeout = 30;
          FastConnectable = true;
          JustWorksRepairing = "confirm";
          Experimental = true;
          Testing = true;
          KernelExperimental = true;
        };
        Policy = {
          AutoEnable = false;
          ReconnectAttempts = 3;
        };
        LE = {
          # Work around BlueZ 5.86 logging an empty default-system-config request.
          EnableAdvMonInterleaveScan = 0;
        };
      };
    };
  };
}
