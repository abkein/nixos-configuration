# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).
{
  pkgs,
  lib,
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
  ];

  age = {
    identityPaths = [
      "/root/keys/actual_age_root.key"
      "${cfg.flakepath}/secrets/keys/yubikey-identity.pub"
    ];
    secrets = {
      "nix-access-tokens.conf" = {
        file = ../../${cfg.secrets}/nix-access-tokens.conf.age;
        owner = cfg.username;
        mode = "0400";
      };
      "nix-netrc" = {
        file = ../../${cfg.secrets}/nix-netrc.age;
        owner = cfg.username;
        mode = "0400";
      };
      "dnscrypt-web" = {
        file = ../../${cfg.secrets}/dnscrypt.web.age;
        mode = "0400";
        owner = "dnscrypt-proxy";
        group = "dnscrypt-proxy";
      };
      "dnscrypt-doh" = {
        file = ../../${cfg.secrets}/dnscrypt.doh.age;
        mode = "0400";
        owner = "dnscrypt-proxy";
        group = "dnscrypt-proxy";
      };
      "ugreen" = {
        file = ../../${cfg.secrets}/ugreen.key.age;
      };
      # "syncthingPass" = {
      #   file = ../../${cfg.secrets}/syncthingPass.age;
      # };
    };
    ageBin = "PATH=$PATH:${lib.makeBinPath [ pkgs.age-plugin-yubikey ]} ${pkgs.age}/bin/age";
  };

  environment.etc.crypttab.text = ''
    urgsms UUID=d54a4db0-83ab-44da-a912-fd14b14a925a /run/agenix/ugreen luks,nofail,noauto,keyfile-timeout=3s,x-systemd.device-timeout=3s
  '';

  fileSystems."/mnt/sms" = {
    device = "/dev/mapper/urgsms";
    fsType = "btrfs";
    options = [
      "nofail"
      "noauto"
      "noatime"
      "compress=zstd:3"
      # "x-systemd.automount"
      "x-systemd.device-timeout=3s"
      "x-systemd.requires=systemd-cryptsetup@urgsms.service"
    ];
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
    samba = {
      enable = true;
      openFirewall = true;
      settings = {
        global = {
          "map to guest" = "Bad User";
        };
        public = {
          path = "/mnt/sms/";
          browseable = "yes";
          "read only" = "yes";
          "guest ok" = "yes";
        };
      };
    };
    udisks2.enable = true;
    # FNIRSI FNB-58
    udev.extraRules = ''
      KERNEL=="hidraw*", ATTRS{idVendor}=="0483", ATTRS{idProduct}=="0038", GROUP="users", MODE="0660"
    '';
    tumbler.enable = true;
    blueman.enable = true;
    gvfs.enable = true;
    homed.enable = true;
    smartd = {
      enable = true;
      autodetect = true;
      notifications.wall.enable = true;
    };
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
    ssh = {
      startAgent = false;
    };
    gnupg = {
      agent = {
        enable = false;
        pinentryPackage = pkgs.wayprompt;
        enableSSHSupport = false;
        # enableExtraSocket =
        enableBrowserSocket = true;
        # settings
      };
    };
  };

  users = {
    groups = {
      # Avahi's upstream DBus policy references this group. Keeping it empty
      # avoids dbus-broker warnings without granting extra SetHostName access.
      netdev = { };
      plugdev = { };
      dnscrypt-proxy = { };
    };
    users = {
      dnscrypt-proxy = {
        isSystemUser = true;
        group = "dnscrypt-proxy";
      };
      "${cfg.username}" = {
        extraGroups = [
          "networkmanager"
          "scanner"
          "lp"
        ];
        # packages = with pkgs; [ ];
      };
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
      lm_sensors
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

  nix = {
    settings = {
      auto-optimise-store = true;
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
