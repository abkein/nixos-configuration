{ config, pkgs, ... }: {
  systemd.user.tmpfiles.rules = [
    "d ${config.home.homeDirectory}/.ssh 0700 ${config.home.username} users - -"
  ];
  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    package = pkgs.openssh;
    enableDefaultConfig = false;
    settings = {
      "*" = {
        AddKeysToAgent = "confirm";
        Compression = "no";
        ConnectionAttempts = 4;
        ControlMaster = "no";
        ControlPath = "${config.home.homeDirectory}/.ssh/master-%r@%n:%p";
        ControlPersist = "no";
        EnableSSHKeysign = "yes";
        HashKnownHosts = "no";
        PermitLocalCommand = "yes";
        ServerAliveCountMax = 3;
        ServerAliveInterval = 3;
        StrictHostKeyChecking = "accept-new";
        UpdateHostKeys = "yes";
        UserKnownHostsFile = "${config.home.homeDirectory}/.ssh/known_hosts";
      };
      topc = {
        header = "Host topc topc.lan";
        HostName = "192.168.0.100";
        User = "kein";
      };
      jeta = {
        header = "Host jeta jeta.lan";
        HostName = "192.168.0.111";
        User = "kein";
      };
      github = {
        header = "Host github github.com";
        HostName = "github.com";
        User = "git";
      };
    };
  };
}
