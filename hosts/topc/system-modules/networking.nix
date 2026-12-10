{ config, pkgs, ... }: {
  imports = [ ../../../universal/system-modules/networking.nix ];

  networking = {
    useDHCP = true;
  };

  services = {
    openssh = {
      enable = true;
      openFirewall = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        AllowUsers = [ "kein" ];
      };
    };
    nix-serve = {
      enable = true;
      package = pkgs.nix-serve-ng;
      openFirewall = true;
      secretKeyFile = config.age.secrets."store-sign".path;
    };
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
  };
}
