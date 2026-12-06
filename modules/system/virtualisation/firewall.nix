{
  den.aspects.virtualisation.dockerFirewall.nixos =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      dockerRanges = [ "172.16.0.0/12" ];
      restrictedSubnets = [ "172.31.19.0/24" ];
      restrictedSubnets6 = [ ];
      lanRanges = [
        "192.168.0.0/16"
        "10.0.0.0/8"
        "169.254.0.0/16"
      ];
      lanAllowedSubnets = [ "172.31.2.0/24" ];
      addressPools = [
        "172.16.0.0/13"
        "172.24.0.0/14"
        "172.28.0.0/15"
        "172.30.0.0/16"
      ];
      poolSize = 24;
      allowQuic = false; # udp 443 (HTTP/3)
      allowNtp = false; # udp 123
      logDrops = false;
      pinAddressPool = true;
      trustedInterface = "tailscale0";
      bridgeInterfaces = [
        "docker0"
        "br-+"
      ];
      dockerRanges6 = [ "fc00::/7" ];
      dnsAllowed = [
        {
          proto = "udp";
          port = 53;
        } # DNS
        {
          proto = "tcp";
          port = 53;
        } # DNS over TCP
      ];
      egressAllowed = [
        {
          proto = "tcp";
          port = 443;
        } # HTTPS
      ]
      ++ dnsAllowed
      ++ lib.optional allowQuic {
        proto = "udp";
        port = 443;
      }
      ++ lib.optional allowNtp {
        proto = "udp";
        port = 123;
      };

      rule = r: "-A DOCKER-USER ${r}";

      drop =
        match:
        lib.optionalString logDrops (
          rule "${match} -m limit --limit 5/min --limit-burst 10 -j LOG --log-prefix \"docker-user-drop: \" --log-level 4\n"
        )
        + rule "${match} -j DROP";

      forBridges = f: lib.concatMapStringsSep "\n" f bridgeInterfaces;
      forEach = xs: f: lib.concatMapStringsSep "\n" f xs;

      restrictedRules = ranges: bridge: subnet: ''
        ${forEach ranges (d: rule "-i ${bridge} -s ${subnet} -d ${d} -j RETURN")}
        ${forEach egressAllowed (
          e: rule "-i ${bridge} -s ${subnet} -p ${e.proto} --dport ${toString e.port} -j RETURN"
        )}
        ${drop "-i ${bridge} -s ${subnet}"}
      '';

      lanRules = bridge: ''
        ${forEach lanRanges (
          l:
          forEach dnsAllowed (
            e: rule "-i ${bridge} -d ${l} -p ${e.proto} --dport ${toString e.port} -j RETURN"
          )
        )}
        ${forEach lanAllowedSubnets (
          s: forEach lanRanges (l: rule "-i ${bridge} -s ${s} -d ${l} -j RETURN")
        )}
        ${forEach lanRanges (l: drop "-i ${bridge} -d ${l}")}
      '';

      rules4 = ''
        *filter
        :DOCKER-USER - [0:0]

        ${rule "-m conntrack --ctstate ESTABLISHED,RELATED -j RETURN"}
        ${rule "-i ${trustedInterface} -j RETURN"}
        ${forBridges lanRules}
        ${forBridges (b: forEach restrictedSubnets (restrictedRules dockerRanges b))}
        ${forBridges (b: forEach dockerRanges (d: rule "-i ${b} -s ${d} -j RETURN"))}
        ${drop ""}
        COMMIT
      '';

      rules6 = ''
        *filter
        :DOCKER-USER - [0:0]

        ${rule "-m conntrack --ctstate ESTABLISHED,RELATED -j RETURN"}
        ${rule "-p ipv6-icmp -j RETURN"}
        ${rule "-i ${trustedInterface} -j RETURN"}
        ${forBridges (b: forEach restrictedSubnets6 (restrictedRules dockerRanges6 b))}
        ${forBridges (b: forEach dockerRanges6 (d: rule "-i ${b} -s ${d} -j RETURN"))}
        ${drop ""}
        COMMIT
      '';

      rules4File = pkgs.writeText "docker-user-v4.rules" rules4;
      rules6File = pkgs.writeText "docker-user-v6.rules" rules6;
    in
    {
      assertions = [
        {
          assertion = config.networking.firewall.enable;
          message = "virtualisation.dockerFirewall needs networking.firewall.enable (it hooks extraCommands).";
        }
        {
          assertion = !config.networking.nftables.enable;
          message = "virtualisation.dockerFirewall is iptables based; Docker's nftables backend has no DOCKER-USER chain.";
        }
      ];

      networking.firewall.extraCommands = ''
        iptables-restore -w --noflush < ${rules4File}
        ${lib.optionalString config.networking.enableIPv6 "ip6tables-restore -w --noflush < ${rules6File}"}
      '';

      # changing addressPools or poolSize restarts docker.service
      virtualisation.docker.daemon.settings = lib.mkIf pinAddressPool {
        default-address-pools = map (base: {
          inherit base;
          size = poolSize;
        }) addressPools;
      };
    };
}
