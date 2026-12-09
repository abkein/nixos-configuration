{
  disko.devices = {
    disk = {
      main = {
        type = "disk";
        device = "/dev/nvme0n1";
        content = {
          type = "gpt";
          partitions = {
            ESP = {
              size = "1G";
              type = "EF00";
              content = {
                type = "filesystem";
                format = "vfat";
                mountpoint = "/boot";
                mountOptions = [ "umask=0077" ];
              };
            };
            luks = {
              size = "100%";
              content = {
                type = "luks";
                name = "crypted";
                extraOpenArgs = [ ];
                askPassword = true;
                # enrollFido2 = true;
                # enrollRecovery = true;
                settings = {
                  # if you want to use the key for interactive login be sure there is no trailing newline
                  # for example use `echo -n "password" > /tmp/secret.key`
                  keyFile = "/topc:UUID=88E9-B330";
                  # fallbackToPassword = true;
                  allowDiscards = false;
                  keyFileTimeout = 5;
                };
                content = {
                  type = "btrfs";
                  extraArgs = [
                    "-f"
                    "--label"
                    "luks-btrfs"
                    "--checksum"
                    "blake2"
                  ];

                  subvolumes =
                    let
                      mountOptions = [
                        "compress=zstd:3"
                        "noatime"
                      ];
                    in
                    {
                      "/root" = {
                        inherit mountOptions;
                        mountpoint = "/";
                      };
                      "/home" = {
                        inherit mountOptions;
                        mountpoint = "/home";
                      };
                      "/nix" = {
                        inherit mountOptions;
                        mountpoint = "/nix";
                      };
                      "/swap" = {
                        mountpoint = "/.swapvol";
                        swap.swapfile.size = "34G";
                      };
                    };
                };
              };
            };
          };
        };
      };
    };
  };
}
