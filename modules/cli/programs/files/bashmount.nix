{
  den.aspects.cli.bashmount.homeManager = { lib, pkgs, ... }: {
    config = lib.mkIf pkgs.stdenv.hostPlatform.isLinux {
      programs.bashmount = {
        enable = true;
        extraConfig = ''
          udisks='auto'
          show_internal='1'
          show_removable='1'
          show_optical='1'
          show_commands='1'
          colourize='1'
          pretty='1'
          mount_options='--options nosuid,noexec,noatime'
          filemanager() {
          ${pkgs.foot}/bin/foot -e ${pkgs.yazi}/bin/yazi "$1" >/dev/null 2>&1
          }
          #exclude=()
        '';
      };
    };
  };
}
