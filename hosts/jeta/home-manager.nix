{
  config,
  pkgs,
  lib,
  ipkgs,
  ...
}:
let
  kdeconnectAutostartMask = pkgs.writeTextFile {
    name = "org.kde.kdeconnect.daemon.desktop";
    destination = "/share/applications/org.kde.kdeconnect.daemon.desktop";
    text = ''
      [Desktop Entry]
      Type=Application
      Name=KDE Connect
      Hidden=true
    '';
  };
  # chatgptWithRuntime = ipkgs.chatgpt.override { withPrimaryRuntime = true; };
  wrappedChatGPT = pkgs.symlinkJoin {
    name = "chatgpt-${ipkgs.chatgpt.version}";
    paths = [ ipkgs.chatgpt ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/chatgpt \
        --set all_proxy socks5h://127.0.0.1:1080 \
        --set CODEX_MCP_NODE_PATH ${pkgs.nodejs}/bin/node \
        --set RUST_LOG DEBUG \
        --prefix PATH:${
          lib.makeBinPath [
            pkgs.nodejs
            pkgs.bubblewrap
          ]
        }
    '';
    inherit (ipkgs.chatgpt) meta passthru;
  };
  wrappedCodex =
    let
      codex = ipkgs.codex;
    in
    pkgs.symlinkJoin {
      name = "codex-${codex.version}";
      paths = [ codex ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/codex \
          --set all_proxy socks5h://127.0.0.1:1080 \
          --set CODEX_MCP_NODE_PATH ${pkgs.nodejs}/bin/node \
          --set RUST_LOG DEBUG \
          --prefix PATH:${
            lib.makeBinPath [
              pkgs.nodejs
              pkgs.bubblewrap
            ]
          }
      '';
      inherit (codex) meta passthru;
    };
  wrappedSonarQubeCLI =
    let
      sonar = pkgs.sonarqube-cli;
    in
    pkgs.symlinkJoin {
      name = "sonar-${sonar.version}";
      paths = [ sonar ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/sonar \
          --set all_proxy "127.0.0.1:1080" \
          --set SONAR_USER_HOME "${config.xdg.configHome}/sonar" \
          --set SONARQUBE_CLI_ORG "abkein"
      '';
      inherit (sonar) meta;
    };
in
{
  imports = [
    ../../universal/home-modules/home.nix
    ../../universal/home-modules/shell.nix
    ../../universal/home-modules/ssh.nix
    ../../universal/home-modules/gnupg.nix
    ../../universal/home-modules/fix-python-history.nix
    ./home-modules
    ../../options/home-manager/zotero
    ../../options/home-manager/better-code
  ];

  # age = {
  #   identityPaths = [ "${config.home.homeDirectory}/Documents/private/actual_age.key" ];
  #   secrets = {
  #     "syncthingPass" = {
  #       file = ../../${cfg.secrets}/syncthingPass.age;
  #     };
  #   };
  #   # ageBin = "PATH=$PATH:${lib.makeBinPath [ pkgs.age-plugin-yubikey ]} ${pkgs.age}/bin/age";
  #   secretsDir = "${cfg.xdg.runtimeDir}/agenix";
  # };

  xdg = {
    userDirs.extraConfig = {
      SCREENSHOTS = "${config.xdg.userDirs.pictures}/Screenshots";
      WALLPAPERS = "${config.xdg.userDirs.pictures}/Wallpapers";
    };
    mime.enable = true;
    autostart = {
      enable = true;
      readOnly = true;
      entries = [ "${kdeconnectAutostartMask}/share/applications/org.kde.kdeconnect.daemon.desktop" ];
    };
    terminal-exec = {
      enable = true;
      settings = {
        # GNOME = [
        #   "org.gnome.Terminal.desktop"
        #   "com.raggesilver.BlackBox.desktop"
        # ];
        default = [ "ghostty.desktop" ];
      };
    };
  };

  dconf.settings."org/blueman/general".plugin-list = [
    "!GameControllerWakelock"
    "!PPPSupport"
    "!DhcpClient"
  ];

  home = {
    stateVersion = "24.11";
    language =
      let
        loc = "en_GB.UTF-8";
      in
      {
        address = loc;
        base = loc;
        collate = loc;
        ctype = loc;
        measurement = loc;
        messages = loc;
        monetary = "en_US.UTF-8";
        name = loc;
        numeric = loc;
        paper = loc;
        telephone = loc;
        time = loc;
      };
    packages = [
      wrappedChatGPT
    ]
    # ++ (with ipkgs; [
    #   # ayugram-desktop
    # ])
    ++ (with pkgs; [
      ayugram-desktop
      ocrmypdf
      thunderbird-latest
      imagemagickBig
      poppler-utils
      texliveFull
      ghostscript
      # backintime-common
      # backintime-qt
      tesseract
      tor-browser

      file-roller
      xdot
      graphviz
      rom
      mdref
      pandoc

      qpwgraph

      nixpkgs-review

      papers
      nomacs

      # text
      geany
      obsidian # configurable
      prettier
      # chatbox
      # aider-chat

      libreoffice-stable
      # crow-translate

      (hunspell.withDicts (
        d: with d; [
          ru-ru
          en-us-large
        ]
      ))

      baobab
      bleachbit

      # image/audio/video
      vlc
      gimp
      inkscape
      # -with-extensions
      # inkscape-extensions.textext

      gucharmap
      networkmanagerapplet

      ipfetch
      cpufetch
      ramfetch

      qrencode
      libnotify

      p7zip # 7z

      veusz

      ffmpeg-full

      # zoom-us
      # electrum

      onlykey
      android-tools

      sonar-scanner-cli
      # sonarqube-cli
      wrappedSonarQubeCLI

      (python3.withPackages (
        ps: with ps; [
          bash-kernel
          ipython
          ipykernel
          isort
          numpy
          pandas
          scipy
          requests
          matplotlib

          plotext
          pypandoc
        ]
      ))
    ]);
  };

  services = {
    udiskie = {
      enable = true;
      automount = false;
      notify = true;
      tray = "auto";
      settings = {
        program_options = {
          password_cache = false;
          terminal = "ghostty +new-window --working-directory=";
        };
      };
    };
    kdeconnect = {
      enable = true;
      indicator = true;
    };
  };

  stylix.targets.micro.enable = false;
  programs = {
    mineru = {
      enable = true;
      homeDir = config.programs.mineru.modelsDir;
      parse = {
        remoteUrl = "http://192.168.0.100:8000";
        tier = "standard";
        ocrMode = "ocr";
      };
    };
    # element-desktop = {
    #   enable = true;
    #   package = pkgs.element-desktop.override {
    #     commandLineArgs = "--password-store=gnome-libsecret --proxy-server=127.0.0.1:1080";
    #   };
    # };
    btop.settings = {
      net_iface = "eth0";
      cpu_sensor = "thermal0/acpitz";
    };
    chromium = {
      enable = true;
      dictionaries = with pkgs.hunspellDictsChromium; [
        en_US
        de_DE
      ];
      extensions = [
        { id = "hehggadaopoacecdllhhajmbjkdcmajg"; } # ChatGPT connector
      ];
    };
    codex = {
      enable = true;
      package = wrappedCodex;
    };
    # claude-code = {
    #   enable = true;
    #   package = ipkgs.claude-code;
    #   configDir = "${config.xdg.configHome}/claude";
    # };
    git = {
      signing = {
        signByDefault = true;
        key = "17027FA2CDE289D5D1613C3994A84F22E630CA42";
        format = "openpgp";
      };
    };
    # mcp = {
    #   enable = true;
    #   servers = {
    #     github = {
    #       command = "${pkgs.github-mcp-server}/bin/github-mcp-server";
    #       args = [ "stdio" ];
    #     };
    #     # nixos = {
    #     #   command = "${pkgs.mcp-nixos}/bin/mcp-nixos";
    #     #   args = [ ];
    #     # };
    #   };
    # };
    # java.enable = true;
    npm.settings = {
      prefix = "${config.xdg.cacheHome}/npm";
    };
    gradle.home = ".local/share/gradle";
  };
}
