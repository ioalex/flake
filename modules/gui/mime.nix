# Default MIME associations for the Linux desktop (xdg.mimeApps is a no-op
# on Darwin). Included from profiles.users.linuxDesktop; also gated here
# so a later include cannot turn it on for mbp.
{
  den.aspects.gui.mimeApps.homeManager =
    { lib, pkgs, ... }:
    lib.mkIf pkgs.stdenv.hostPlatform.isLinux (
      let
        inherit (lib)
          attrsets
          flatten
          listToAttrs
          mapAttrsToList
          ;

        defaultApps = {
          text = [ "nvim.desktop" ];
          image = [ "imv-dir.desktop" ];
          audio = [ "mpv.desktop" ];
          video = [ "mpv.desktop" ];
          directory = [ "dev.noctalia.luciole.desktop" ];
          browser = [ "zen-beta.desktop" ];
          writer = [ "writer.desktop" ];
          calc = [ "calc.desktop" ];
          impress = [ "impress.desktop" ];
          pdf = [ "org.pwmt.zathura.desktop" ];
          archive = [ "xarchiver.desktop" ];
          claude = [ "com.anthropic.Claude.desktop" ];
          mpv = [ "mpv-handler.desktop" ];
          discord = [ "vesktop.desktop" ];
          slack = [ "slack.desktop" ];
        };

        mimeMap = {
          text = [
            "text/plain"
            "text/markdown"
            "text/x-markdown"
            "text/x-shellscript"
            "text/x-python"
            "text/css"
            "text/csv"
            "text/x-makefile"
            "text/x-tex"
            "text/xml"
            "text/javascript"
            "text/yaml"
            "text/x-yaml"
            "application/json"
            "application/xml"
            "application/javascript"
            "application/x-javascript"
            "application/yaml"
            "application/x-yaml"
            "application/toml"
            "application/x-toml"
          ];
          image = [
            "image/avif"
            "image/bmp"
            "image/gif"
            "image/heic"
            "image/heif"
            "image/jpeg"
            "image/jxl"
            "image/png"
            "image/svg+xml"
            "image/tiff"
            "image/vnd.microsoft.icon"
            "image/webp"
          ];
          audio = [
            "application/ogg"
            "application/x-ogg"
            "audio/aac"
            "audio/flac"
            "audio/m4a"
            "audio/mp4"
            "audio/mpeg"
            "audio/ogg"
            "audio/opus"
            "audio/wav"
            "audio/webm"
            "audio/x-flac"
            "audio/x-m4a"
            "audio/x-matroska"
            "audio/x-ms-wma"
            "audio/x-opus+ogg"
            "audio/x-vorbis+ogg"
            "audio/x-wav"
          ];
          video = [
            "application/x-matroska"
            "video/3gpp"
            "video/3gpp2"
            "video/mp2t"
            "video/mp4"
            "video/mpeg"
            "video/ogg"
            "video/quicktime"
            "video/webm"
            "video/x-flv"
            "video/x-m4v"
            "video/x-matroska"
            "video/x-ms-asf"
            "video/x-ms-wmv"
            "video/x-msvideo"
          ];
          directory = [ "inode/directory" ];
          browser = [
            "application/x-extension-htm"
            "application/x-extension-html"
            "application/x-extension-shtml"
            "application/x-extension-xht"
            "application/x-extension-xhtml"
            "application/xhtml+xml"
            "text/html"
            "x-scheme-handler/about"
            "x-scheme-handler/chrome"
            "x-scheme-handler/http"
            "x-scheme-handler/https"
            "x-scheme-handler/unknown"
          ];
          writer = [
            "application/msword"
            "application/rtf"
            "application/vnd.oasis.opendocument.text"
            "application/vnd.openxmlformats-officedocument.wordprocessingml.document"
          ];
          calc = [
            "application/vnd.ms-excel"
            "application/vnd.oasis.opendocument.spreadsheet"
            "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"
          ];
          impress = [
            "application/vnd.ms-powerpoint"
            "application/vnd.oasis.opendocument.presentation"
            "application/vnd.openxmlformats-officedocument.presentationml.presentation"
          ];
          pdf = [ "application/pdf" ];
          archive = [
            "application/gzip"
            "application/java-archive"
            "application/vnd.android.app-bundle"
            "application/vnd.android.package-archive"
            "application/vnd.appimage"
            "application/vnd.bzip3"
            "application/vnd.comicbook-rar"
            "application/vnd.comicbook+zip"
            "application/vnd.debian.binary-package"
            "application/vnd.efi.iso"
            "application/vnd.ms-cab-compressed"
            "application/vnd.rar"
            "application/vnd.snap"
            "application/vnd.squashfs"
            "application/x-7z-compressed"
            "application/x-archive"
            "application/x-arj"
            "application/x-bzip"
            "application/x-bzip-compressed-tar"
            "application/x-bzip1"
            "application/x-bzip1-compressed-tar"
            "application/x-bzip2"
            "application/x-bzip2-compressed-tar"
            "application/x-bzip3"
            "application/x-bzip3-compressed-tar"
            "application/x-cb7"
            "application/x-cbt"
            "application/x-cd-image"
            "application/x-compress"
            "application/x-compressed-tar"
            "application/x-cpio"
            "application/x-cpio-compressed"
            "application/x-java-archive"
            "application/x-lha"
            "application/x-lrzip"
            "application/x-lrzip-compressed-tar"
            "application/x-lz4"
            "application/x-lz4-compressed-tar"
            "application/x-lzip"
            "application/x-lzip-compressed-tar"
            "application/x-lzma"
            "application/x-lzma-compressed-tar"
            "application/x-lzop"
            "application/x-rar"
            "application/x-rpm"
            "application/x-rzip"
            "application/x-rzip-compressed-tar"
            "application/x-source-rpm"
            "application/x-tar"
            "application/x-tarz"
            "application/x-tzo"
            "application/x-xz"
            "application/x-xz-compressed-tar"
            "application/x-zip-compressed-fb2"
            "application/x-zpaq"
            "application/x-zstd-compressed-tar"
            "application/zip"
            "application/zstd"
          ];
          claude = [ "x-scheme-handler/claude" ];
          mpv = [ "x-scheme-handler/mpv-handler" ];
          discord = [ "x-scheme-handler/discord" ];
          slack = [ "x-scheme-handler/slack" ];
        };

        associations = listToAttrs (
          flatten (mapAttrsToList (key: map (type: attrsets.nameValuePair type defaultApps."${key}")) mimeMap)
        );
      in
      {
        xdg.mimeApps = {
          enable = true;
          associations.added = associations;
          defaultApplications = associations;
        };
        xdg.configFile."mimeapps.list".force = true;
        xdg.dataFile."applications/mimeapps.list".force = true;
      }
    );
}
