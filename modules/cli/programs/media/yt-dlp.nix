{
  den.aspects.cli.yt-dlp.homeManager = {
    programs.yt-dlp = {
      enable = true;
      settings.format = "bestvideo[ext=mp4]+bestaudio[ext=m4a]/best[ext=mp4]/best";
    };
  };
}
