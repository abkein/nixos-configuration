{ pkgs, ... }: {
  imports = [
    ../../universal/home-modules/home.nix
    ../../universal/home-modules/shell.nix
    ../../universal/home-modules/ssh.nix
    ../../universal/home-modules/gnupg.nix
    ../../universal/home-modules/fix-python-history.nix
  ];

  home = {
    stateVersion = "26.11";
    packages = with pkgs; [
      (python3.withPackages (
        ps: with ps; [
          bash-kernel
          ipython
          ipykernel
          isort
          numpy
          pandas
          scipy
          requests
        ]
      ))
    ];
  };

  programs = {
    btop.settings = {
      cpu_sensor = "it8613/temp3";
    };
  };
}
