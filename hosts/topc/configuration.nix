{ config, cfg, ... }: {
  imports = [
    ../../universal/system-modules/user.nix
    ../../universal/system-modules/core.nix
    ../../universal/system-modules/zram.nix
    ../../universal/system-modules/ssd.nix
    ./hardware-configuration.nix
    ./system-modules
  ];

  age = {
    identityPaths = [ "/root/keys/actual_age_root.key" ];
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
      "store-key" = {
        file = ../../secrets/agenix/jeta/store-key;
        mode = "0400";
      };
      "ugreen" = {
        file = ../../${cfg.secrets}/ugreen.key.age;
      };
    };
  };

  environment.etc.crypttab.text = ''
    urgsms UUID=d54a4db0-83ab-44da-a912-fd14b14a925a ${
      config.age.secrets."ugreen".path
    } luks,nofail,noauto,keyfile-timeout=3s,x-systemd.device-timeout=3s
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

  users.users = {
    ${cfg.username} = {
      # packages = with pkgs; [ ];
      openssh.authorizedKeys.keys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJF5/M+hRBcahbnuGK+iHB0obByeYzJxsKKRHpO7gxXP"
      ];
    };
  };

  nix = {
    settings = {
      substituters = [
        "https://mirror.yandex.ru/nixos?priority=30"
        "https://cache.nixos.org?priority=50"
      ];
      extra-substituters = [ "http://192.168.0.111:5000?priority=10" ];
      extra-trusted-public-keys = [ "jeta-1:Y2hPvmr9B/krpVcZ2ILBMBVibRVtnr334u5Jjuwo33Y=" ];
    };
  };

  system.stateVersion = "26.11";
}
