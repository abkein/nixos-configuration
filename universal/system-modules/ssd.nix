{ ... }: {
  services.smartd = {
    enable = true;
    autodetect = true;
    notifications.wall.enable = true;
  };

  nix.settings.auto-optimise-store = true;
}
