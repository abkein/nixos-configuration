{ ... }: {
  imports = [
    ./immich
    ./disko.nix
    ./networking.nix
    ./dnscrypt-proxy
    ./mineru.nix
    ./xray
  ];
}
