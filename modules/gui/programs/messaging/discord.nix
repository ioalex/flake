{ inputs, ... }: {
  flake-file.inputs.nixcord.url = "github:4evy/nixcord";

  den.aspects.messaging.discord.homeManager = {
    imports = [ inputs.nixcord.homeModules.nixcord ];

    programs.nixcord = {
      enable = true;
      discord.enable = false;
      vesktop.enable = true;
      config = {
        autoUpdate = true;
        autoUpdateNotification = true;
        useQuickCss = true;
        enabledThemeLinks = [
          "https://raw.githubusercontent.com/shvedes/discord-gruvbox/refs/heads/main/gruvbox-dark.theme.css"
        ];
        frameless = true;
        plugins = {
          accountPanelServerProfile.enable = true;
          betterSettings.enable = true;
          characterCounter.enable = true;
          clearUrls.enable = true;
          crashHandler.enable = true;
          disableDeepLinks.enable = true;
          fullSearchContext.enable = true;
          onePingPerDm.enable = true;
          pictureInPicture.enable = true;
          replaceGoogleSearch = {
            enable = true;
            replacementEngine = "DuckDuckGo";
          };
          silentTyping.enable = true;
          webContextMenus.enable = true;
          webKeybinds.enable = true;
          webScreenShareFixes.enable = true;
        };
      };
    };
  };
}
