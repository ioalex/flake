{
  den.aspects.dev.lua.homeManager = { pkgs, ... }: {
    # 5.1 to match neovim's luajit (selene std lua51+vim)
    home.packages = with pkgs; [
      lua5_1
      lua51Packages.luacheck
    ];
  };
}
