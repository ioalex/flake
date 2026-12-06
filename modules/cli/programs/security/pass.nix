{
  den.aspects.cli.pass.homeManager =
    { config, ... }:
    {
      programs.password-store = {
        enable = true;
        settings.PASSWORD_STORE_DIR = "${config.xdg.dataHome}/password-store";
      };
    };
}
