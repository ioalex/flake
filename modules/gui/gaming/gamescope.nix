{
  den.aspects.gaming.gamescope.nixos.programs.gamescope = {
    enable = true;
    # cap_sys_nice wrapper breaks gamescope inside Steam's bwrap sandbox (nixpkgs #351516)
    capSysNice = false;
  };
}
