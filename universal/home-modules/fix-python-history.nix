{ config, cfg, ... }: {
  home.sessionVariables = {
    PYTHONPYCACHEPREFIX = "${config.xdg.cacheHome}/python";
    PYTHON_HISTORY = "${config.xdg.stateHome}/python_history";
    PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonrc";
    IPYTHONDIR = "${config.xdg.configHome}/ipython";
    JUPYTER_CONFIG_DIR = "${config.xdg.configHome}/jupyter";
    JUPYTER_RUNTIME_DIR = "${cfg.xdg.runtimeDir}/jupyter";
    MYPY_CACHE_DIR = "${config.xdg.cacheHome}/mypy";
    RUFF_CACHE_DIR = "${config.xdg.cacheHome}/ruff";
  };

  xdg.configFile.pythonstartup = {
    target = "python/pythonrc";
    enable = true;
    executable = false;
    force = true;
    text = ''
      # file: $PYTHONSTARTUP
      pass
    '';
  };
}
