{ config, ... }: {
  age.secrets."disk-samsung-9100-pro".file = ./secrets/disk-samsung-9100-pro.age;

  environment.etc.crypttab.text = ''
    samsung9100pro UUID=d54a4db0-83ab-44da-a912-fd14b14a925a ${
      config.age.secrets."disk-samsung-9100-pro".path
    } luks,nofail,noauto,keyfile-timeout=3s,x-systemd.device-timeout=3s
  '';

  fileSystems."/mnt/sms" = {
    device = "/dev/mapper/samsung9100pro";
    fsType = "btrfs";
    options = [
      "nofail"
      "noauto"
      "noatime"
      "compress=zstd:3"
      # "x-systemd.automount"
      # Waiting for the mapper includes LUKS unlock time. Keep the short device timeout in crypttab only.
      "x-systemd.requires=systemd-cryptsetup@samsung9100pro.service"
    ];
  };
}
