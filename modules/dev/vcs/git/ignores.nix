{
  den.aspects.dev.git.homeManager = {
    programs.git.ignores = [
      # XDG / system cache dirs
      ".cache"
      ".local/share"

      # Node
      "node_modules/"

      # Python
      "*.pyc"
      "__pycache__/"
      "venv/"
      "VENV/"
      "*.egg-info/"
      ".tox/"
      ".pytest_cache/"
      ".mypy_cache/"
      ".ruff_cache/"

      # Other VCS
      ".hg/"
      ".hgignore"
      ".hgsigs"
      ".hgsub"
      ".hgsubstate"
      ".hgtags"
      ".svn/"
      ".bzr/"
      ".bzrignore"
      ".tgitconfig"

      # macOS
      ".DS_Store"
      ".DS_Store?"
      "._*"
      ".Spotlight-V100"
      ".Trashes"
      ".AppleDouble"
      ".LSOverride"
      ".DocumentRevisions-V100"
      ".fseventsd"
      ".TemporaryItems"
      ".VolumeIcon.icns"
      ".com.apple.timemachine.donotpresent"

      # Windows
      "ehthumbs.db"
      "ehthumbs_vista.db"
      "Thumbs.db"
      "Thumbs.db:encryptable"
      "[Dd]esktop.ini"

      # Linux
      ".fuse_hidden*"
      ".directory"
      ".Trash-*"
      "*.stackdump"

      # Log files
      "*.log"
      "panic*.log.*"

      # IDEs
      ".idea/"
      ".rubymine_helpers/"
      ".vscode/"
      "*.code-workspace"

      # Editor temp / buffer files
      "*.kate-swp"
      "*.swp"
      "*.swo"
      "*~"
      "[._]*.un~"
      ".netrwhist"
      "tags"

      # Compiled source
      "*.com"
      "*.class"
      "*.dll"
      "*.exe"
      "*.o"
      "*.so"
      "*.dylib"
      "*.lrs"
      "*.res"
      "*.compiled"
      "*.dbg"
      "*.ppu"
      "*.or"
      "*.a"

      # Archives
      "*.7z"
      "*.bz2"
      "*.bzip"
      "*.bzip2"
      "*.cab"
      "*.dmg"
      "*.gz"
      "*.gzip"
      "*.iso"
      "*.jar"
      "*.lzma"
      "*.rar"
      "*.tar"
      "*.tgz"
      "*.xar"
      "*.xz"
      "*.zip"
      "*.zst"

      # Package management / installers
      "*.deb"
      "*.egg"
      "*.gem"
      "*.msi"
      "*.msm"
      "*.msp"
      "*.rpm"
      "*.txz"
      "*.xpi"

      # Backup / temp files
      "*.bak"
      "*.gho"
      "*.orig"
      "*.ori"
      "*.tmp"

      # LibreOffice lock files
      ".~lock.*#"
    ];
  };
}
