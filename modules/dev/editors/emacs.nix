{
  den.aspects.dev.emacs.homeManager =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.emacs = {
        enable = true;
        package = pkgs.emacs-nox;
      };
      services.emacs.enable = false;

      xdg.configFile.emacs = config.dots.live "modules/dev/editors/_emacs";

      # load config in batch mode so straight.el clones and builds every package
      home.activation.emacsPackages =
        let
          emacsDir = "${config.xdg.configHome}/emacs";
        in
        lib.hm.dag.entryAfter [ "linkGeneration" ] ''
          export PATH="${lib.makeBinPath [ pkgs.git ]}:$PATH"
          export XDG_CONFIG_HOME="${config.xdg.configHome}" XDG_DATA_HOME="${config.xdg.dataHome}"
          # first run only: skip once straight.el has built packages
          if [ ! -d "${config.xdg.dataHome}/emacs/straight/build" ]; then
            run ${lib.getExe config.programs.emacs.finalPackage} --batch \
              -l "${emacsDir}/early-init.el" -l "${emacsDir}/init.el" || true
          fi
        '';
    };
}
