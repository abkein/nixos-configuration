{ ... }: {
  imports = [
    ./facter
    ./pstate.nix
    ./redmibook-acpi-override
  ];
}
