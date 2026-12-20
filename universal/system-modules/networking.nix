{ pkgs, cfg, ... }: {
  networking = {
    hostName = cfg.hostname;
    nameservers = [
      "127.0.0.1"
      "::1"
    ];
    nftables = {
      enable = true;
      # tables = {
      #   filter = {
      #     enable = true;
      #     name = "output";
      #     family = "inet";
      #     content = ''
      #       chain output {
      #         type filter hook output priority filter;
      #         oifname != "lo" tcp dport 53 counter drop
      #         oifname != "lo" udp dport 53 counter drop
      #       }
      #     '';
      #   };
      # };
    };
    firewall = {
      enable = true;
      backend = "nftables";
      allowPing = true;
      checkReversePath = true;
      logRefusedConnections = true;
      logRefusedPackets = true;
      logReversePathDrops = true;
      allowedTCPPorts = [ 5001 ];
    };
  };

  services = {
    openssh = {
      enable = true;
      settings = {
        PermitRootLogin = "no";
        PasswordAuthentication = false;
        KbdInteractiveAuthentication = false;
        AllowUsers = [ cfg.username ];
      };
    };
    vnstat.enable = true;
    resolved.enable = true;
    dnscrypt-proxy = {
      enable = true;
      settings = {
        listen_addresses = [
          "127.0.0.1:53"
          "[::1]:53"
        ];

        http3 = true;
        # ipv4_servers = false;
        ipv6_servers = true;
        block_ipv6 = false;
        require_dnssec = true;
        require_nolog = true;
        require_nofilter = true;
        # skip_incompatible = true;

        # cache_size = 4096;
        cache_min_ttl = 3600; # Default: 2400
        # cache_max_ttl = 86400;
        # cache_neg_min_ttl = 60;
        # cache_neg_max_ttl = 600;

        sources.public-resolvers = {
          urls = [
            "https://raw.githubusercontent.com/DNSCrypt/dnscrypt-resolvers/master/v3/public-resolvers.md"
            "https://download.dnscrypt.info/resolvers-list/v3/public-resolvers.md"
          ];
          cache_file = "/var/lib/dnscrypt-proxy/public-resolvers.md";
          minisign_key = "RWQf6LRCGA9i53mlYecO4IzT51TGPpvWucNSCh1CBM0QTaLn73Y7GFO3";
        };

        # Optional: choose exact upstreams from the resolver list.
        # server_names = [ "cloudflare" "quad9-dnscrypt-ip4-filter-pri" ];
      };
    };
  };

  programs = {
    traceroute.enable = true;
    tcpdump.enable = true;
  };

  environment.systemPackages = with pkgs; [
    curl
    inetutils
    nmap
    dig
    wget
    iperf
    ndisc6
    ethtool

    openvpn
    speedtest-cli
    ooniprobe-cli
  ];
}
