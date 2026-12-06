{
  den.aspects.dev.npm.homeManager = { config, ... }: {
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
