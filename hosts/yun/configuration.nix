{ cfg, ... }: {
  imports = [
    ../../universal/system-modules/user.nix
    ../../universal/system-modules/core.nix
    ../../universal/system-modules/zram.nix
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
    };
  };

  time.timeZone = "Europe/Helsinki";

  nix = {
    settings = {
      substituters = [
        "https://cache.nixos.org?priority=50"
        "https://nix-community.cachix.org?priority=60"
        "https://cache.numtide.com?priority=70"
      ];
      trusted-public-keys = [
        "nix-community.cachix.org-1:mB9FSh9qf2dCimDSUo8Zy7bkq5CX+/rkCWyvRCYg3Fs="
        "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g="
      ];
    };
  };

  system.stateVersion = "25.11";
}
