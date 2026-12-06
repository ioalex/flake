{
  den.aspects.dev.stylua.homeManager =
    { pkgs, ... }:
    {
      home.packages = [ pkgs.stylua ];

      xdg.configFile."stylua/stylua.toml".source = (pkgs.formats.toml { }).generate "stylua.toml" {
        column_width = 120;
        line_endings = "Unix";
        indent_type = "Spaces";
        indent_width = 2;
        quote_style = "AutoPreferDouble";
        no_call_parentheses = false;
      };
    };
}
