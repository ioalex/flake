{
  den.aspects.cli.ripgrep.homeManager = {
    programs.ripgrep = {
      enable = true;

      arguments = [
        "--hidden"
        "--follow"
        "--no-ignore"
        "--glob=!{.git,.gitsecret,.svn,.tldr,node_modules,Bin,Trash,vendor,.next,.turbo,.contentlayer}"
        "--glob=!*.{lock}"
        "--glob=!{package-lock.json,pnpm-lock.yaml,lazy-lock.json}"
        "--max-columns=10000"
        "--smart-case"
        "--sort=path"
        "--colors=match:fg:0xca,0xa9,0xfa"
        "--colors=match:style:bold"
      ];
    };

    programs.ripgrep-all.enable = true;
  };
}
