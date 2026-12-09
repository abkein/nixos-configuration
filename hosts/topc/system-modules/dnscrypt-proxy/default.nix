{ config, pkgs, ... }: {
  age.secrets = {
    "dnscrypt-web" = {
      mode = "0400";
      owner = "dnscrypt-proxy";
      group = "dnscrypt-proxy";
    };
    "dnscrypt-doh" = {
      mode = "0400";
      owner = "dnscrypt-proxy";
      group = "dnscrypt-proxy";
    };
  };

  users = {
    groups.dnscrypt-proxy = { };
    users.dnscrypt-proxy = {
      isSystemUser = true;
      group = "dnscrypt-proxy";
    };
  };

  services = {
    resolved.settings.Resolve.MulticastDNS = false;
    dnscrypt-proxy.settings = {
      monitoring_ui = {
        enabled = true;
        listen_address = "127.0.0.1:8181";
        username = "admin";
        password = "admin";
        tls_certificate = ./dnscrypt-web.topc.crt;
        tls_key = config.age.secrets."dnscrypt-web".path;
        enable_query_log = true;
        privacy_level = 0;
      };
      cloaking_rules = pkgs.writeText "dns-cloaking-rules" ''
        =localhost 127.0.0.1
        =localhost ::1
        =dnscrypt.home.arpa 127.0.0.1
        =dnscrypt.home.arpa ::1
        =dnscrypt.topc.home.arpa 127.0.0.1
        =dnscrypt.topc.home.arpa ::1
        =dnscrypt.jeta.home.arpa 192.168.0.111
        =doh.home.arpa 127.0.0.1
        =doh.home.arpa ::1
        =doh.topc.home.arpa 127.0.0.1
        =doh.topc.home.arpa ::1
        =doh.jeta.home.arpa 192.168.0.111
        =immich.home.arpa 127.0.0.1
        =immich.home.arpa ::1
        =immich.topc.home.arpa 127.0.0.1
        =immich.topc.home.arpa ::1
      '';

      cloak_ttl = 60;
      local_doh = {
        listen_addresses = [
          "127.0.0.1:3000"
          "[::1]:3000"
        ];
        path = "/dns-query";
        cert_file = ./dnscrypt-doh.topc.crt;
        cert_key_file = config.age.secrets."dnscrypt-doh".path;
      };
    };
  };
}
