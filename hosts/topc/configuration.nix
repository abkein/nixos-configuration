{ mylib, ... }: {
  imports = [
    ../../universal/system-modules/user.nix
    ../../universal/system-modules/core.nix
    ../../universal/system-modules/zram.nix
    ../../universal/system-modules/ssd.nix
    ./hardware-configuration.nix
    ./system-modules
    ../../devices/disk-samsung-9100-pro.nix
  ];

  age = {
    identityPaths = [ "/root/keys/actual_age_root.key" ];
    secrets = mylib.loadAgenixRules ./secrets/agenix-rules.nix;
  };

  time.timeZone = "Europe/Moscow";

  services.openssh.settings.AllowUsers = [ "nix-ssh" ];

  nix = {
    # Restricted to the Nix daemon over SSH. Trusted Nix access is root-equivalent.
    sshServe = {
      enable = true;
      protocol = "ssh-ng";
      trusted = true;
      keys = [
        "restrict ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIIOxm3KZ1LBPgYe9CPGFYrm1ekUddHhOEvjLHenuuei9 jeta-nix-builder"
      ];
    };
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
