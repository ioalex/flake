{ inputs, lib, ... }:
let
  installAddon = slug: {
    installation_mode = "force_installed";
    install_url = "https://addons.mozilla.org/firefox/downloads/latest/${slug}/latest.xpi";
  };

  pref = value: {
    Value = value;
    Status = "default";
  };
in
{
  flake-file.inputs.zen-browser = {
    url = "github:0xc000022070/zen-browser-flake";
    inputs.nixpkgs.follows = "nixpkgs";
    inputs.home-manager.follows = "home-manager";
  };

  den.aspects.gui.zen =
    { host, ... }:
    {
      provides.to-hosts.darwin.homebrew.casks = [ "zen" ];
    }
    // lib.optionalAttrs (host.class == "nixos") {
      homeManager = {
        imports = [ inputs.zen-browser.homeModules.beta ];

        programs.zen-browser = {
          enable = true;
          policies = {
            DisableAppUpdate = true;
            DisableTelemetry = true;
            DontCheckDefaultBrowser = true;
            DisablePocket = true;
            DisableFirefoxStudies = true;
            OfferToSaveLogins = false;
            PasswordManagerEnabled = false;
            EnableTrackingProtection = {
              Value = true;
              Cryptomining = true;
              Fingerprinting = true;
            };
            ExtensionSettings = {
              "uBlock0@raymondhill.net" = installAddon "ublock-origin";
              "keepassxc-browser@keepassxc.org" = installAddon "keepassxc-browser";
            };
            Preferences = {
              "browser.aboutConfig.showWarning" = pref false;
              "browser.tabs.warnOnClose" = pref false;
              "widget.use-xdg-desktop-portal.file-picker" = pref 1;
              "media.hardware-video-decoding.force-enabled" = pref true;
            };
          };
        };
      };
    };
}
