{ ... }: {
  imports = [
    ./hypr
    ./desktop-utils
    ./vscode
    ./firefox.nix
    ./ssh.nix
    ./keepassxc.nix
    ./zotero.nix
    ./syncthing.nix
    ./files
    ./fixes.nix
    # ./thunderbird.nix
    # ./zen-browser.nix
  ];
}
