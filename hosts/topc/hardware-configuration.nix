{ pkgs, ... }:

{
  imports = [
    # (modulesPath + "/installer/scan/not-detected.nix")
    ./hardware-modules
  ];

  services.hardware.bolt.enable = true;

  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:00:01.1", ATTR{power/control}="on"
    ACTION=="add", SUBSYSTEM=="pci", KERNEL=="0000:00:01.2", ATTR{power/control}="on"
  '';

  boot = {
    loader = {
      systemd-boot = {
        enable = true;
        configurationLimit = 20;
        editor = false;
      };
      efi.canTouchEfiVariables = true;
    };
    initrd = {
      availableKernelModules = [
        "nvme"
        "xhci_pci"
        "thunderbolt"
        "usb_storage"
        "usbhid"
        "sd_mod"
        "uas"
      ];
      kernelModules = [
        "dm-snapshot"
        "cryptd"
      ]
      ++ [
        # for unattended decryption on boot
        "xhci_pci"
        "uas"
        "usb_storage"
        "sd_mod"
        "vfat"
        "nls_cp437"
        "nls_iso8859_1"
      ];
      # for unattended decryption on boot
      supportedFilesystems = [ "vfat" ];
    };
    kernelModules = [ "kvm-amd" ];
    # extraModulePackages = [ ];
  };

  hardware = {
    amdgpu.opencl.enable = true;
    graphics = {
      enable = true;
      extraPackages = with pkgs; [ mesa.opencl ];
    };
    enableRedistributableFirmware = true;
    cpu.amd.updateMicrocode = true;
  };
}
