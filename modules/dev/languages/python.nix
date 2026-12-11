{
  den.aspects.dev.python.homeManager = { config, pkgs, ... }: {
    home = {
      # uv handles venvs and project pythons, python3 is the global interpreter
      packages = with pkgs; [
        python3
        ruff
        uv
      ];

      sessionVariables = {
        PYTHONSTARTUP = "${config.xdg.configHome}/python/pythonrc";
        PYTHON_HISTORY = "${config.xdg.stateHome}/python_history";
        PYTHONPYCACHEPREFIX = "${config.xdg.cacheHome}/python";
        PYTHONUSERBASE = "${config.xdg.dataHome}/python";
        RUFF_CACHE_DIR = "${config.xdg.cacheHome}/ruff";
      };

      sessionPath = [ "${config.xdg.dataHome}/python/bin" ];
    };

    xdg.configFile."python/pythonrc".text = ''
      import os
      import atexit
      import readline

      history = os.path.join(os.environ['XDG_STATE_HOME'], 'python_history')
      try:
          readline.read_history_file(history)
      except OSError:
          pass

      def write_history():
          try:
              readline.write_history_file(history)
          except OSError:
              pass

      atexit.register(write_history)
    '';
  };
}
