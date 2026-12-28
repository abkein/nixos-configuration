#TODO: change shebangs with direct path to a system's bash executable
{
  config,
  pkgs,
  lib,
  ...
}:
let
  generic = {
    enable = true;
    executable = true;
    force = true;
  };
in
{
  home.packages = with pkgs; [ wf-recorder ];
  home.file = {
    record-script = generic // {
      target = "./execs/record-script.sh";
      source = ./record-script.sh;
    };
  };
  xdg.configFile = {
    mypy = {
      enable = true;
      executable = false;
      force = true;
      target = "mypy/config";
      text = lib.generators.toINI { } {
        mypy =
          let
            pythonVersion = pkgs.python3.version;
            pythonVerisionMajorMinor = lib.substring 0 4 pythonVersion;
          in
          {
            allow_redefinition = false;
            allow_redefinition_old = false;
            allow_untyped_globals = false;
            cache_dir = "${config.xdg.cacheHome}/mypy";
            cache_fine_grained = true;
            exclude_gitignore = true;
            extra_checks = true;
            follow_imports = "normal";
            ignore_missing_imports = false;
            implicit_optional = false;
            implicit_reexport = false;
            incremental = true;
            local_partial_types = true;
            native_parser = true;
            python_version = pythonVerisionMajorMinor;
            platform = "linux";
            sqlite_cache = true;
            strict = true;
            strict_bytes = true;
            strict_equality = true;
            strict_equality_for_none = true;
            warn_no_return = true;
            warn_redundant_casts = false;
            warn_return_any = true;
            warn_unreachable = true;
            warn_unused_ignores = true;
          };
      };
    };
  };
}
