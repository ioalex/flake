{ inputs, ... }: {
  flake-file.inputs.nix-vscode-extensions = {
    url = "github:nix-community/nix-vscode-extensions";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  den.aspects.dev.vscodium = {
    homeManager =
      { lib, pkgs, ... }:
      let
        csharp = lib.attrByPath [ "muhammad-sammy" "csharp" ] null ovsx;
        nve = inputs.nix-vscode-extensions.extensions.${pkgs.stdenv.hostPlatform.system};
        ovsx =
          if pkgs.stdenv.hostPlatform.isLinux then
            (nve.forVSCodeVersion (toEngine pkgs.vscodium.version)).open-vsx
          else
            nve.open-vsx;
        toEngine =
          v:
          let
            parts = lib.splitString "." v;
          in
          "${builtins.elemAt parts 0}.${builtins.elemAt parts 1}.0";
      in
      {
        programs.vscodium = {
          enable = true;

          mutableExtensionsDir = false;

          profiles.default = {
            userSettings = {
              "workbench.welcome.enabled" = false;
              "workbench.startupEditor" = "newUntitledFile";
              "window.title" = "\${rootPath}\${separator}\${appName}";
              "files.hotExit" = "onExitAndWindowClose";
              "workbench.statusBar.feedback.visible" = false;
              "explorer.confirmDragAndDrop" = false;
              "explorer.compactFolders" = false;
              "editor.renderLineHighlight" = "gutter";
              "workbench.editor.labelFormat" = "short";
              "editor.fontSize" = 15;
              "editor.fontFamily" =
                "'JetBrainsMono Nerd Font', 'FiraCode Nerd Font', Hasklig, Consolas, Inconsolata, 'UbuntoMono Nerd Font', Cascadia Code, Menlo, Monaco, 'Courier New', monospace";
              "editor.fontWeight" = "400";
              "editor.fontLigatures" = true;
              "workbench.iconTheme" = "material-icon-theme";
              "explorer.sortOrder" = "type";
              "files.exclude" = {
                ".history" = true;
                "**/*.build" = true;
                "**/*.err" = true;
                "**/*.rec" = true;
                "**/.git" = true;
                "**/.svn" = true;
                "**/.hg" = true;
                "**/CVS" = true;
                "**/.DS_Store" = true;
                "**/*._*" = true;
                "**/coverage" = true;
                "**/node_modules" = true;
              };
              "search.useReplacePreview" = false;
              "search.exclude" = {
                "**/.meteor/local" = true;
                "**/node_modules" = true;
                "**/bower_components" = true;
                "**/dist" = true;
                "**/public_gen" = true;
              };
              "keyboard.dispatch" = "keyCode";
              "editor.quickSuggestions" = {
                other = true;
                comments = false;
                strings = false;
              };
              "editor.tabCompletion" = "on";
              "editor.suggest.localityBonus" = true;
              "editor.wordBasedSuggestions" = "matchingDocuments";
              "editor.cursorBlinking" = "smooth";
              "editor.cursorSmoothCaretAnimation" = "on";
              "editor.cursorWidth" = 2;
              "editor.cursorSurroundingLines" = 5;
              "editor.foldingStrategy" = "indentation";
              "editor.scrollBeyondLastLine" = false;
              "editor.wordWrap" = "on";
              "editor.semanticHighlighting.enabled" = true;
              "editor.snippetSuggestions" = "top";
              "editor.renderWhitespace" = "trailing";
              "editor.tabSize" = 2;
              "editor.rulers" = [
                80
                120
              ];
              "editor.smoothScrolling" = true;
              "editor.codeLens" = false;
              "editor.minimap.size" = "fit";
              "editor.codeActionsOnSave" = {
                "source.fixAll" = "explicit";
                "source.organizeImports" = "explicit";
              };
              "editor.codeActionsOnSaveTimeout" = 1000;
              "diffEditor.maxComputationTime" = 0;
              "editor.accessibilityPageSize" = 10;
              "editor.formatOnPaste" = true;
              "editor.formatOnSave" = true;
              "editor.linkedEditing" = true;
              "javascript.preferences.quoteStyle" = "double";
              "typescript.preferences.quoteStyle" = "double";
              "files.eol" = "\n";
              "files.insertFinalNewline" = true;
              "files.trimTrailingWhitespace" = true;
              "terminal.integrated.fontFamily" = "'JetBrainsMono Nerd Font'";
              "terminal.integrated.fontSize" = 14;
              "terminal.external.windowsExec" = "C:\\Users\\alex\\AppData\\Local\\Microsoft\\WindowsApps\\wt.exe";
              "terminal.external.osxExec" = "Alacritty.app";
              "terminal.external.linuxExec" = "st";
              "terminal.integrated.profiles.linux" = {
                "zsh (login)" = {
                  path = "/usr/sbin/zsh";
                  args = [ "-l" ];
                };
              };
              "terminal.integrated.rendererType" = "dom";
              "terminal.integrated.inheritEnv" = false;
              "terminal.explorerKind" = "external";
              "terminal.integrated.cursorBlinking" = true;
              "terminal.integrated.enableBold" = true;
              "terminal.integrated.rightClickCopyPaste" = true;
              "[html]" = {
                "editor.suggest.insertMode" = "replace";
                "editor.defaultFormatter" = "esbenp.prettier-vscode";
              };
              "[nunjucks]" = {
                "editor.suggest.insertMode" = "replace";
                "editor.defaultFormatter" = "esbenp.prettier-vscode";
              };
              "[css]" = {
                "editor.suggest.insertMode" = "replace";
                "editor.defaultFormatter" = "esbenp.prettier-vscode";
              };
              "[scss]" = {
                "editor.suggest.insertMode" = "replace";
              };
              "[less]" = {
                "editor.suggest.insertMode" = "replace";
              };
              "[javascript]" = {
                "editor.defaultFormatter" = "esbenp.prettier-vscode";
              };
              "[json]" = {
                "editor.quickSuggestions" = {
                  strings = true;
                };
              };
              "[jsonc]" = {
                "editor.quickSuggestions" = {
                  strings = true;
                };
                "editor.suggest.insertMode" = "replace";
              };
              "[yaml]" = {
                "editor.autoIndent" = "keep";
                "editor.insertSpaces" = true;
                "editor.tabSize" = 2;
              };
              "[shellscript]" = {
                "files.eol" = "\n";
              };
              "[git-commit]" = {
                "editor.rulers" = [ 72 ];
              };
              "emmet.includeLanguages" = {
                nunjucks = "html";
                njk = "html";
                markdown = "html";
              };
              "emmet.excludeLanguages" = [
                "typescript"
                "typescriptreact"
                "javascript"
              ];
              "files.associations" = {
                "*.html" = "html";
                "*.njk" = "nunjucks";
                ".stylelintrc" = "json";
                ".prettierrc" = "json";
              };
              "grunt.autoDetect" = "on";
              "jake.autoDetect" = "on";
              "gulp.autoDetect" = "on";
              "git.enableSmartCommit" = true;
              "git.confirmSync" = false;
              "git.autoStash" = true;
              "git.autofetch" = true;
              "git.postCommitCommand" = "push";
              "git.alwaysShowStagedChangesResourceGroup" = true;
              "extensions.autoUpdate" = true;
              "extensions.ignoreRecommendations" = true;
              "editor.defaultFormatter" = "esbenp.prettier-vscode";
              "prettier.eslintIntegration" = true;
              "eslint.alwaysShowStatus" = true;
              "material-icon-theme.showUpdateMessage" = false;
              "material-icon-theme.activeIconPack" = "react_redux";
              "material-icon-theme.files.associations" = {
                ".stow-local-ignore" = "../../../icons/gnu";
                ".stow-global-ignore" = "../../../icons/gnu";
                ".stowrc" = "../../../icons/gnu";
              };
              "color-highlight.markerType" = "dot-before";
              "auto-close-tag.SublimeText3Mode" = true;
              "liveServer.settings.donotVerifyTags" = true;
              "liveServer.settings.donotShowInfoMsg" = true;
              "cSpell.userWords" = [
                "Entrypoint"
                "SVGs"
                "browserslist"
                "commitlint"
                "crossorigin"
                "dotfiles"
                "htmlhint"
                "preconnect"
                "shellcheck"
                "stylelint"
              ];
              "cSpell.enabled" = true;
              "projectManager.git.baseFolders" = [ "~/Projects" ];
              "vsintellicode.modify.editor.suggestSelection" = "choseToUpdateConfiguration";
              "workbench.colorTheme" = "Gruvbox Material Dark";
              "javascript.updateImportsOnFileMove.enabled" = "always";
              "workbench.editorAssociations" = {
                "*.ipynb" = "jupyter.notebook.ipynb";
              };
              "security.workspace.trust.untrustedFiles" = "open";
              "window.zoomLevel" = 2;
              "redhat.telemetry.enabled" = false;
            };

            keybindings = [
              {
                key = "ctrl+]";
                command = "workbench.action.nextSideBarView";
                when = "sideBarFocus";
              }
              {
                key = "ctrl+[";
                command = "workbench.action.previousSideBarView";
                when = "sideBarFocus";
              }
              {
                key = "ctrl+0";
                command = "-workbench.action.focusSideBar";
              }
              {
                key = "ctrl+0";
                when = "!sideBarFocus";
                command = "workbench.action.focusSideBar";
              }
              {
                key = "ctrl+0";
                when = "sideBarFocus";
                command = "workbench.action.focusActiveEditorGroup";
              }
              {
                key = "ctrl+`";
                command = "workbench.action.terminal.focus";
              }
              {
                key = "ctrl+`";
                command = "workbench.action.focusActiveEditorGroup";
                when = "terminalFocus";
              }
            ];

            extensions =
              let
                e = pkgs.vscode-extensions;
              in
              [
                e.docker.docker
                e.esbenp."prettier-vscode"
                e.geequlim."godot-tools"
                e."llvm-vs-code-extensions"."vscode-clangd"
                e."ms-azuretools"."vscode-containers"
                e."ms-azuretools"."vscode-docker"
                e."ms-dotnettools"."vscode-dotnet-runtime"
                e.redhat."vscode-yaml"
                e.vadimcn."vscode-lldb"
                e.alefragnani."project-manager"
                e.formulahendry."auto-close-tag"
                e.naumovs."color-highlight"
                e.pkief."material-icon-theme"
                e.ritwickdey.liveserver
                e.sainnhe."gruvbox-material"
                e.streetsidesoftware."code-spell-checker"
              ]
              ++ [
                ovsx.alfish."godot-files"
                ovsx.eddiedover."gdscript-formatter-linter"
                ovsx.franneck94."vscode-c-cpp-config"
                ovsx.jeanp413."open-remote-ssh"
              ]
              # csharp ships platform-specific Open VSX builds
              ++ lib.optional (csharp != null) csharp;
          };
        };

        home.sessionVariables = {
          CODEEDITOR = "codium";
        };
      };

    # macOS gets VSCodium from the cask
    homeDarwin = { lib, ... }: {
      programs.vscodium.package = null;
      # after the language toolchain paths, as before the class split
      home.sessionPath = lib.mkAfter [ "/Applications/VSCodium.app/Contents/Resources/app/bin" ];
    };

    brew.casks = [ "vscodium" ];
  };
}
