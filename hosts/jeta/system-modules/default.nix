{ ... }: {
  imports = [
    ./wayland
    ./disko.nix
    ./networking.nix
    ./xray
    ./proxychains.nix
    ./printing.nix
    ./fixes.nix
    ./dnscrypt-proxy
    # ./syncthing.nix
    # ./flatpak.nix
  ];
}
