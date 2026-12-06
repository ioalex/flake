{
  den.aspects.desktop.session.nixos =
    { pkgs, ... }:
    {
      xdg.portal = {
        enable = true;
        extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
        xdgOpenUsePortal = true;
      };

      programs.dconf.enable = true;
      services = {
        udisks2.enable = true;
        gvfs.enable = true;
      };

      environment.sessionVariables = {
        NIXOS_OZONE_WL = "1";
        ELECTRON_OZONE_PLATFORM_HINT = "auto";
        QT_WAYLAND_DISABLE_WINDOWDECORATION = "1";
        GNUPGHOME = "$HOME/.local/share/gnupg";
      };

      fonts = {
        enableDefaultPackages = true;
        packages = with pkgs; [
          noto-fonts
          noto-fonts-cjk-sans
        ];
      };
    };
}
