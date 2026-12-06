{
  # More inotify watches
  den.aspects.tuning.inotify.nixos = {
    boot.kernel.sysctl."fs.inotify.max_user_watches" = 524288;
  };
}
