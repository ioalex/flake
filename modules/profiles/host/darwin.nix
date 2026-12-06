{ den, ... }:
let
  inherit (den.aspects) macos;
in
{
  den.aspects.profiles.hosts.macosBase = {
    includes = [
      macos.macosDefaults
      macos.determinateNix
      macos.brew
    ];
  };
}
