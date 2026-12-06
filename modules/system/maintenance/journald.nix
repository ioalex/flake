{
  den.aspects.maintenance.journald.nixos = {
    services.journald.settings.Journal = {
      SystemMaxUse = "500M";
      MaxRetentionSec = "1month";
    };
  };
}
