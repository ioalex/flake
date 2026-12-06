{ config, ... }:
let
  inherit (config) vars;
in
{
  den.aspects.dev.git.homeManager = { config, ... }: {
    programs.git = {
      settings = {
        branch.autosetupmerge = true;

        color = {
          ui = "auto";
          branch = {
            current = "green";
            remote = "yellow";
            upstream = "cyan";
          };
          diff = {
            meta = "yellow bold";
            frag = "magenta bold";
            old = "red bold";
            new = "green bold";
          };
          status = {
            added = "green";
            changed = "yellow";
            untracked = "red";
          };
        };

        commit.template = "${config.home.homeDirectory}/.config/git/commitmsg";

        core = {
          editor = "nvim";
          autocrlf = false;
          whitespace = "space-before-tab,-indent-with-non-tab,trailing-space";
        };

        diff = {
          external = "difft";
          renames = true;
          mnemonicPrefix = true;
          colorMoved = "default";
        };

        fetch = {
          recurseSubmodules = "on-demand";
          prune = true;
          pruneTags = true;
        };

        ghq.root = "${config.home.homeDirectory}/Projects/ghq";

        grep = {
          break = true;
          heading = true;
          lineNumber = true;
          extendedRegexp = true;
        };

        help.autocorrect = 20;

        init.defaultBranch = "main";

        log = {
          abbrevCommit = true;
          follow = true;
        };

        merge = {
          log = true;
          ff = "only";
          conflictstyle = "zdiff3";
        };

        pull = {
          rebase = false;
          ff = "only";
        };

        push = {
          default = "current";
          autoSetupRemote = true;
        };

        rebase = {
          autosquash = true;
          autostash = true;
        };

        status = {
          short = true;
          submoduleSummary = true;
          showUntrackedFiles = "all";
        };
        url = {
          "https://github.com/".insteadOf = "gh:";
          "git@github.com:".pushInsteadOf = [
            "gh:"
            "git://github.com/"
            "https://github.com/"
          ];
          "https://gist.github.com/".insteadOf = "gist:";
          "git@gist.github.com:".pushInsteadOf = [
            "gist:"
            "git://gist.github.com/"
            "https://gist.github.com/"
          ];
          "https://gitlab.com/".insteadOf = "gl:";
          "git@gitlab.com:".pushInsteadOf = [
            "gl:"
            "git://gitlab.com/"
            "https://gitlab.com/"
          ];
          "https://aur.archlinux.org/".insteadOf = "aur:";
          "aur@aur.archlinux.org:".pushInsteadOf = "aur:";
          "https://bitbucket.org/".insteadOf = "bb:";
          "ssh://git@git.${vars.domain}:222/".insteadOf = "not:";
          "git@git.sr.ht:".insteadOf = "sh:";
          "https://git.suckless.org/".insteadOf = "suckless:";
        };
      };
    };
  };
}
