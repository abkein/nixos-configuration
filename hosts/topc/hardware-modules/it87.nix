{ config, pkgs, ... }:
let
  it87 = config.boot.kernelPackages.it87.overrideAttrs (old: {
    version = "unstable-2026-08-25";

  src = pkgs.fetchFromGitHub {
    owner = "frankcrawford";
    repo = "it87";
    rev = "e4acfda0b104f63d92868ec628775923b1ad9da8";
    hash = "sha256-vMt+LFm5nM1pw9v4eXEqcZOi1WQ1XVq/LB4DbnKQDF4=";
  };
  });
in
{
  boot.extraModulePackages = [ it87 ];

  boot.kernelModules = [ "it87" ];
}
