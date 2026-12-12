{ ... }: {
  imports = [
    ./disko.nix
    ./networking.nix
    ./dnscrypt-proxy
    ./mineru.nix
    ./xray
  ];
}
