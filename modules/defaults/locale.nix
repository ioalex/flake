{ config, lib, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.defaults.locale = {
    os.time.timeZone = lib.mkDefault vars.timezone;
    nixos.i18n.defaultLocale = lib.mkDefault vars.locale;
  };
}
