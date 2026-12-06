{
  den.aspects.gui.keepassxc = {
    homeManager =
      { lib, pkgs, ... }:
      {
        config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
          programs.keepassxc = {
            enable = true;
            settings = {
              General = {
                AutoTypeHideExpiredEntry = true;
                MinimizeOnOpenUrl = true;
              };
              Browser = {
                Enabled = true;
                AlwaysAllowAccess = true;
                BestMatchOnly = true;
                SearchInAllDatabases = true;
                UpdateBinaryPath = false;
              };
              GUI = {
                ColorPasswords = true;
                HidePasswords = true;
                MonospaceNotes = true;
                MinimizeOnClose = true;
                MinimizeOnStartup = true;
                MinimizeToTray = true;
                ShowExpiredEntriesOnDatabaseUnlockOffsetDays = 1;
                ShowTrayIcon = true;
                TrayIconAppearance = "monochrome";
              };
              PasswordGenerator = {
                Length = 30;
                SpecialChars = true;
              };
              Security = {
                ClearClipboardTimeout = 15;
                EnableCopyOnDoubleClick = true;
                IconDownloadFallback = true;
                LockDatabaseScreenLock = true;
              };
            };
          };
        };
      };

    provides.to-hosts.darwin.homebrew.casks = [ "keepassxc" ];
  };
}
