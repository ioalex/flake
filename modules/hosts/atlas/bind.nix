{
  # let traefik bind the Tailscale IP before tailscaled has brought it up at boot
  den.aspects.atlas.nixos.boot.kernel.sysctl = {
    "net.ipv4.ip_nonlocal_bind" = 1;
    "net.ipv6.ip_nonlocal_bind" = 1;
  };
}
