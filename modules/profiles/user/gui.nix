{ den, ... }:
let
  inherit (den.aspects)
    gui
    documents
    messaging
    media
    finance
    services
    ;
in
{
  den.aspects.profiles.users.gui = {
    includes = [
      services.pcloud
      gui.zen
      gui.espanso
      gui.keepassxc
      gui.xarchiver
      gui.pwvucontrol
      documents.zathura
      documents.obsidian
      messaging.discord
      messaging.slack
      media.spicetify
      finance.tradingview
    ];
  };
}
