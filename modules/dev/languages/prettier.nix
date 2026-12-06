{
  den.aspects.dev.prettier.homeManager =
    { config, pkgs, ... }:
    {
      home.packages = [
        pkgs.prettier
        pkgs.prettierd
      ];

      home.sessionVariables.PRETTIERD_DEFAULT_CONFIG = "${config.xdg.configHome}/prettier/.prettierrc";

      xdg.configFile."prettier/.prettierrc".source = (pkgs.formats.json { }).generate "prettierrc" {
        semi = true;
        trailingComma = "all";
        singleQuote = false;
        printWidth = 80;
      };

      xdg.configFile."prettier/.prettierignore".text = ''
        dist
        tmp
        bin
        logs
        node_modules

        # No parser can be inferred for the following:
        .editorconfig
        .gitignore
        html-minifier.conf
        .prettierignore
        netlify.toml
      '';
    };
}
