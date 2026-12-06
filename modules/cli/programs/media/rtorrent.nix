{
  den.aspects.cli.rtorrent.homeManager =
    { config, lib, ... }:
    let
      home = config.home.homeDirectory;
      downloads = "${home}/Downloads";
      torrents = "${downloads}/Torrents";
      session = "${home}/.local/share/rtorrent/session";
      version = config.programs.rtorrent.package.version;
      listenBlock =
        if lib.versionAtLeast version "0.16.20" then
          ''
            network.listen.port.range.set = 50000-50000
            network.listen.port.random.set = no
          ''
        else
          ''
            network.port_range.set = 50000-50000
            network.port_random.set = no
          '';
      encryptionBlock =
        if lib.versionAtLeast version "0.16.18" then
          ''
            protocol.encryption.set = prefer
          ''
        else
          ''
            protocol.encryption.set = allow_incoming,try_outgoing,enable_retry
          '';
    in
    {
      programs.rtorrent = {
        enable = true;
        extraConfig = ''
          throttle.global_up.max_rate.set_kb = 300
          directory.default.set = ${torrents}
          session.path.set = ${session}
          schedule2 = watch_directory,5,5,load.start=${downloads}/*.torrent
          dht.mode.set = on
          ${listenBlock}${encryptionBlock}
          throttle.max_uploads.set = 100
          throttle.max_uploads.global.set = 250
          throttle.min_peers.normal.set = 20
          throttle.max_peers.normal.set = 60
          throttle.min_peers.seed.set = 30
          throttle.max_peers.seed.set = 80
          trackers.numwant.set = 80
          pieces.memory.max.set = 4096M
          network.http.dns_cache_timeout.set = 25
          schedule2 = monitor_diskspace,15,60,((close_low_diskspace,1000M))
        '';
      };

      home.activation.rtorrentDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
        $DRY_RUN_CMD mkdir -p "${torrents}" "${session}"
      '';
    };
}
