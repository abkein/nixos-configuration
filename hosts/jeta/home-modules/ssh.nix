{
  config,
  pkgs,
  lib,
  ...
}:
let
  ssh-creds = import ../shadow/ssh-creds.nix;
  keepassxc_ssh_prompt = pkgs.writeShellScript "keepassxc_ssh_prompt.sh" ''
    set -euo pipefail

    host=$1
    port=$2
    shift
    shift

    declare -i counter=0

    until ${config.programs.ssh.package}/bin/ssh-add -l &> /dev/null
    do
      if [[ $counter -ge 10 ]]; then
        break
      fi
      counter=$counter+1
      echo "Waiting for agent. Please unlock the database."
      ${pkgs.libnotify}/bin/notify-send --app-name="KeepassXC_SSH_prompt" "SSH: No keys were found" "Waiting for KeePassXC database unlock"
      ${config.programs.keepassxc.package}/bin/keepassxc &> /dev/null
      sleep 5
    done

    exec ${pkgs.netcat}/bin/nc "$@" "$host" "$port"
  '';
  ssh-notify = pkgs.writeShellScript "ssh-notify.sh" ''
    set -euo pipefail

    remote_username=$1
    hostname_cli=$2
    port=$3
    hostname=$4
    alias=$5

    home=${config.home.homeDirectory}
    declare -a ignore_patterns=()
    declare -i idx
    if [[ -r "$home/.ssh/notify-ignore" ]]; then
      readarray -t ignore_patterns < "$home/.ssh/notify-ignore"
      for (( idx=0 ; idx<''${#ignore_patterns[@]} ; idx++ )) ; do
        pattern=''${ignore_patterns[idx]%%#*}
        pattern=''${pattern[idx]%%+([[:blank:]])}
        pattern=''${pattern[idx]##+([[:blank:]])}
        ignore_patterns[$idx]="$pattern"
      done
    fi

    declare -a progs=()
    declare -i pid=$$
    while (($pid > 1)); do
      cmd=$(${pkgs.coreutils}/bin/tr '\0' ' ' < "/proc/$pid/cmdline")
      for pattern in "''${ignore_patterns[@]}"; do
        [[ $pid =~ $pattern ]]  && { echo 'ignoring by pid'; exit 0; }
        [[ $cmd =~ $pattern ]] && { echo 'ignoring by cmd'; exit 0; }
      done
      prog=$(${pkgs.gawk}/bin/awk '{print $1}' <<< "$cmd")
      progs+=("$pid: ''${prog##*/}")
      pid=$(${pkgs.gawk}/bin/awk '{print $4}' < "/proc/$pid/stat")
    done

    str="─''${progs[-1]}\n"
    indent="  └─"
    for (( idx=''${#progs[@]}-2 ; idx>0 ; idx-- )) ; do
      str="$str$indent''${progs[idx]}\n"
      indent="  $indent"
    done

    ${pkgs.libnotify}/bin/notify-send \
      -a SSH \
      "New session" \
      "$remote_username@$hostname_cli:$port\\nHostname: $hostname\\nAlias: $alias\\n$str"
  '';
  mkProxyCommand =
    args:
    lib.escapeShellArgs (
      [
        "${keepassxc_ssh_prompt}"
        "%h"
        "%p"
      ]
      ++ args
    );
  genericProxyCommand = mkProxyCommand [ ];
  mkAddress =
    {
      host,
      port ? null,
    }:
    host + (lib.optionalString (port != null) ":${toString port}");
  mkProxyCommandWProxy =
    {
      protocol ? null,
      host,
      port ? null,
    }:
    mkProxyCommand (
      (lib.optionals (protocol != null) [
        "-X"
        (toString protocol)
      ])
      ++ [
        "-x"
        (mkAddress { inherit host port; })
      ]
    );
in
{
  systemd.user.tmpfiles.rules = [
    "d ${config.home.homeDirectory}/.ssh 0700 ${config.home.username} users - -"
    "r ${config.home.homeDirectory}/.ssh/notify-ignore - - - - -"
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
        LocalCommand = lib.escapeShellArgs [
          "${ssh-notify}"
          "%r"
          "%n"
          "%p"
          "%h"
          "%k"
        ];
        PermitLocalCommand = "yes";
        ProxyCommand = genericProxyCommand;
        ServerAliveCountMax = 3;
        ServerAliveInterval = 3;
        StrictHostKeyChecking = "accept-new";
        UpdateHostKeys = "yes";
        UserKnownHostsFile = "${config.home.homeDirectory}/.ssh/known_hosts";
        # VisualHostKey = "yes";
      };
      fisher = with ssh-creds.fisher; {
        header = "Host fisher ${host}";
        HostName = host;
        User = user;
        WarnWeakCrypto = "no-pq-kex";
      };
      yun = with ssh-creds.yun; {
        header = "Host yun ${host}";
        HostName = host;
        User = "kein";
      };
      yun6 = with ssh-creds.yun6; {
        header = "Host yun6 ${host}";
        HostName = host;
        User = "kein";
        AddressFamily = "inet6";
      };
      topc = {
        header = "Host topc topc.lan";
        HostName = "192.168.0.100";
        User = "kein";
      };
      github = {
        header = "Host github github.com";
        HostName = "github.com";
        User = "git";
      };
      freedesktop = {
        header = "Host freedesktop gitlab.freedesktop ssh.gitlab.freedesktop.org";
        HostName = "ssh.gitlab.freedesktop.org";
        User = "git";
        ProxyCommand = mkProxyCommandWProxy {
          protocol = 5;
          host = "127.0.0.1";
          port = 1080;
        };
      };
    };
  };
}
