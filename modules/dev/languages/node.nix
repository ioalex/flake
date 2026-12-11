{
  den.aspects.dev.node.homeManager = { config, pkgs, ... }: {
    home = {
      packages = with pkgs; [
        nodejs
        pnpm
        eslint_d
        npm-check-updates
      ];

      sessionVariables = {
        NPM_CONFIG_USERCONFIG = "${config.xdg.configHome}/npm/npmrc";
        PNPM_HOME = "${config.xdg.dataHome}/pnpm";
        NODE_REPL_HISTORY = "${config.xdg.dataHome}/node_repl_history";
      };

      # pnpm takes priority
      sessionPath = [
        "${config.xdg.dataHome}/pnpm"
        "${config.xdg.dataHome}/pnpm/bin"
        "${config.xdg.dataHome}/npm/bin"
      ];
    };

    xdg.configFile."npm/npmrc".text = ''
      init.license=MIT
      init.author.name=Alex He
      init.author.email=alex@alexhe.io
      prefix=${config.xdg.dataHome}/npm
      cache=${config.xdg.cacheHome}/npm
      store-dir=${config.xdg.dataHome}/pnpm/store/v11
    '';
  };
}
