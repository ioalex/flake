{ config, ... }:
let
  denDir = config.vars.denDir;
in
{
  den.aspects.cli.scripts.homeManager =
    { config, ... }:
    {
      home.file.".local/scripts" = {
        source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/${denDir}/modules/cli/scripts/_bin";
        force = true;
      };
    };
}
