{
  flake-file.inputs = {
    darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs-darwin";
    };
  };

  den.aspects.macos.macosDefaults.darwin = { host, ... }: {
    networking.localHostName = host.hostName;

    system.defaults = {
      NSGlobalDomain = {
        ApplePressAndHoldEnabled = false;
        NSWindowShouldDragOnGesture = true;
        InitialKeyRepeat = 15;
        KeyRepeat = 2;
        AppleShowScrollBars = "Always";
        NSAutomaticCapitalizationEnabled = false;
        NSAutomaticSpellingCorrectionEnabled = false;
        NSAutomaticQuoteSubstitutionEnabled = false;
        NSAutomaticDashSubstitutionEnabled = false;
        NSAutomaticInlinePredictionEnabled = false;
        NSAutomaticPeriodSubstitutionEnabled = false;
        NSAutomaticWindowAnimationsEnabled = false;
        AppleShowAllExtensions = true;
        NSNavPanelExpandedStateForSaveMode = true;
        NSNavPanelExpandedStateForSaveMode2 = true;
        AppleMeasurementUnits = "Centimeters";
        AppleMetricUnits = 1;
        AppleTemperatureUnit = "Celsius";
      };

      finder = {
        QuitMenuItem = true;
        AppleShowAllFiles = true;
        AppleShowAllExtensions = true;
        ShowPathbar = true;
        ShowStatusBar = true;
        FXPreferredViewStyle = "Nlsv";
        _FXShowPosixPathInTitle = true;
        _FXSortFoldersFirst = true;
        NewWindowTarget = "Home";
      };

      dock = {
        autohide = true;
        autohide-delay = 0.0;
        show-recents = false;
        mru-spaces = false;
        minimize-to-application = true;
      };

      trackpad = {
        Clicking = true;
        TrackpadRightClick = true;
      };

      WindowManager = {
        EnableStandardClickToShowDesktop = false;
      };

      loginwindow = {
        GuestEnabled = false;
        DisableConsoleAccess = true;
      };

      screensaver = {
        askForPassword = true;
        askForPasswordDelay = 0;
      };

      menuExtraClock = {
        IsAnalog = false;
        ShowDate = 1;
        ShowDayOfWeek = true;
        ShowDayOfMonth = true;
        Show24Hour = false;
        ShowAMPM = true;
        ShowSeconds = false;
        FlashDateSeparators = false;
      };

      CustomUserPreferences = {
        "com.apple.desktopservices" = {
          DSDontWriteNetworkStores = true;
          DSDontWriteUSBStores = true;
        };
      };
    };
  };
}
