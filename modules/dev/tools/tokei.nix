{
  den.aspects.dev.tokei.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.tokei ];

      xdg.configFile."tokei/tokei.toml".source = (pkgs.formats.toml { }).generate "tokei.toml" {
        columns = 80;
        sort = "lines";
        treat_doc_strings_as_comments = true;
      };
    };
}
