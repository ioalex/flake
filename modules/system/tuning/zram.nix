{
  den.aspects.tuning.zram.nixos = {
    zramSwap = {
      enable = true;
      memoryPercent = 25;
      priority = 100;
    };
  };
}
