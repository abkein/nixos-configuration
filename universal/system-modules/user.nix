{ pkgs, cfg, ... }: {
  users.users.${cfg.username} = {
    home = cfg.userhome;
    uid = cfg.uid;
    isNormalUser = true;
    description = "Ab Kein";
    createHome = true;
    extraGroups = [
      "wheel"
      "input"
    ];
    # packages = with pkgs; [ ];
    shell = pkgs.zsh;
    openssh.authorizedKeys.keys = [
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJF5/M+hRBcahbnuGK+iHB0obByeYzJxsKKRHpO7gxXP"
    ];
  };
}
