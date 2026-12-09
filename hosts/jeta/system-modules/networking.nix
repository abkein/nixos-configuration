{
  config,
  pkgs,
  lib,
  ...
}:
{
  imports = [ ../../../universal/system-modules/networking.nix ];

  networking = {
    networkmanager = {
      enable = true;
      wifi = {
        # powersave = false;
        backend = "iwd";
      };
      plugins = with pkgs; [
        networkmanager-openvpn
        networkmanager-ssh
      ];
      # dns = "none";
      # dhcp = "dhcpd";
    };
    # modemmanager.enable = true;
    # proxy =
    #   let
    #     httpp = "http://127.0.0.1:1081";
    #     httpsp = "http://127.0.0.1:1081";
    #   in
    #   {
    #     # default = "http://user:password@proxy:port/";
    #     default = httpp;
    #     httpProxy = httpp;
    #     httpsProxy = httpsp;
    #     noProxy = "127.0.0.1,localhost,internal.domain";
    #   };
    firewall = {
      extraInputRules =
        let
          lanSubnet = "192.168.0.0/24";
          # Helper: take a protocol ("tcp"/"udp"), list of interfaces, and list of ports
          allowLAN =
            proto: ifnames: ports:
            lib.concatMapStringsSep "\n" (
              port:
              lib.concatMapStringsSep "\n" (
                ifname: ''iifname "${ifname}" ip saddr ${lanSubnet} ${proto} dport ${toString port} accept''
              ) ifnames
            ) ports;
        in
        lib.concatStringsSep "\n" [
          (allowLAN "tcp"
            [ "wlan0" "eth0" ]
            [
              22 # SSH
              1716 # KDEconnect
              5000 # nix-serve
              139 # Samba
              445 # Samba
            ]
          )
          (allowLAN "udp"
            [ "wlan0" "eth0" ]
            [
              1716 # KDEconnect
              137 # Samba
              138 # Samba
            ]
          )
        ];
    };
  };

  services = {
    openssh = {
      enable = true;
      openFirewall = false;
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
      openFirewall = false;
      secretKeyFile = config.age.secrets."store-sign".path;
    };
  };
}
