{
  den.aspects.dev.ovw.homeManager =
    { config, pkgs, ... }:
    let
      ovw = pkgs.buildGoModule {
        pname = "ovw";
        version = "1.3.0";
        src = pkgs.fetchFromGitHub {
          owner = "roie";
          repo = "ovw";
          rev = "v1.3.0";
          hash = "sha256-80dMmaDtCGNsCUrqVnPPNtuDv0PaWEyimjenhj0i4U8=";
        };
        vendorHash = "sha256-y8QcWr7sw39v7kNYBBqmA76ndrsh284ikWvfajNE+XQ=";
        doCheck = false;
        meta.mainProgram = "ovw";
      };
    in
    {
      home.packages = [ ovw ];

      xdg.configFile."ovw/config.toml".source = (pkgs.formats.toml { }).generate "ovw-config.toml" {
        roots = [
          config.dots.dirs.projects
          config.dots.dirs.sync
          config.dots.root
          "/srv/docker"
        ];
        max_depth = 0;
        scan_nested_projects = false;
        ignore_dirs = [
          "node_modules"
          ".git"
          "dist"
          "build"
          "target"
          ".next"
          ".nuxt"
          ".svelte-kit"
          ".turbo"
          ".cache"
          "coverage"
          "vendor"
          ".venv"
          "venv"
          "__pycache__"
        ];
        project_markers = [
          ".git"
          "package.json"
          "Cargo.toml"
          "go.mod"
          "pyproject.toml"
          "deno.json"
          "bun.lock"
          "bun.lockb"
        ];
        stale_days = 30;
        show_unpushed = true;
        note_fallback_commit = true;
        note_fallback_description = true;
        note_show_branch = true;
        default_branches = [
          "main"
          "master"
          "trunk"
        ];
        statuses = [
          "active"
          "parked"
          "shipped"
          "idea"
        ];
        columns = [
          "name"
          "stack"
          "activity"
          "status"
          "note"
        ];
        sort_by = "activity";
        sort_dir = "desc";
        stack = {
          show_unknown = true;
          aliases = {
            "Cloudflare Workers" = "CF";
            "React Native" = "RN";
            "TypeScript" = "TS";
            "JavaScript" = "JS";
          };
        };
        editor = "nvim";
        shell = "zsh";
      };
    };
}
