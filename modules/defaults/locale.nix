{ config, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.defaults.locale = {
    os.time.timeZone = vars.timezone;
    nixos.i18n.defaultLocale = vars.locale;
  };
}
