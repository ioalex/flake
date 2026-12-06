{
  den.aspects.networking.networkManager = {
    nixos = {
      networking.networkmanager.enable = true;
      networking.useDHCP = false;
      preservation.preserveAt."/persist".directories = [
        {
          directory = "/etc/NetworkManager/system-connections";
          mode = "0700";
        }
        "/var/lib/NetworkManager"
      ];
    };

    provides.to-users.homeManager =
      { lib, pkgs, ... }:
      {
        config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          home.packages = [ pkgs.networkmanager_dmenu ];

          xdg.configFile."networkmanager-dmenu/config.ini".text = ''
            [dmenu]
            dmenu_command = fuzzel --dmenu
            compact = True
            list_saved = True
            wifi_chars = ▂▄▆█

            [dmenu_passphrase]
            obscure = True

            [editor]
            terminal = foot
            gui_if_available = False
          '';
        };
      };
  };
}
