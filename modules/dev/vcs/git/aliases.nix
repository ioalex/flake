{
  den.aspects.dev.git.homeManager = {
    programs.git = {
      settings = {
        alias = {
          aliases = ''config --get-regexp "alias.*"'';
          conf = "config --global -l";
          whoami = "config user.email";
          st = "status -sb";
          co = "checkout";
          fo = "fetch origin";
          ci = "commit";
          cm = "commit -m";
          amend = "commit --amend --no-edit";
          fixup = "commit --fixup";
          empty = "commit --allow-empty";
          lg = "log --graph --all --pretty=format:'%Cred%h%Creset - %s %Cgreen(%cr) %C(bold blue)%an%Creset %C(yellow)%d%Creset'";
          last = "log -1 HEAD --stat";
          se = ''!git rev-list --all | xargs git \grep -F'';
          rv = "remote -v";
          up = "remote rename origin upstream";
          spull = "submodule update --recursive --remote";
          sweep = "!git branch --merged main | grep -v 'main$' | xargs git branch -d && git remote prune origin";
          unstage = "reset HEAD --";
          d = "!git --no-pager diff";
          dt = "difftool";
          pdiff = "diff --no-ext-diff";
          dlog = "-c diff.external=difft log -p --ext-diff";
          dshow = "-c diff.external=difft show --ext-diff";
        };
      };
    };
  };
}
