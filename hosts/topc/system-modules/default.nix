{ ... }: {
  imports = [
    ./disko.nix
    ./networking.nix
    ./dnscrypt-proxy
    ./facter
  ];
}
