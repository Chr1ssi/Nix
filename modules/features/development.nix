{ config, ... }:

{
  flake.modules.nixos.development = {
    # Zed extensions download conventional Linux binaries (language servers).
    programs.nix-ld.enable = true;

    home-manager.sharedModules = [ config.flake.modules.homeManager.development ];
  };

  flake.modules.homeManager.development =
    { lib, pkgs, ... }:
    let
      visPlugins = {
        vis-cursors = pkgs.fetchFromGitHub {
          owner = "erf";
          repo = "vis-cursors";
          rev = "ddea23c7a19f70316bc3431efbade49aca39f474";
          hash = "sha256-ij/78EEKnZ+XVIgIkXqFzsD4L3Xbz8bjqBLhLCRcdBA=";
        };
        vis-fzf-open = pkgs.fetchFromGitHub {
          owner = "guillaumecherel";
          repo = "vis-fzf-open";
          rev = "d190b233e4a89e92837e065594e70988dc758444";
          hash = "sha256-MRsdjI5zjhZhwZO1rppKpIxRjSujG3ZVg2fSg612rPY=";
        };
      };
    in
    {
      programs.git.enable = true;

      programs.gh.enable = true;

      programs.claude-code.enable = true;

      programs.opencode = {
        enable = true;

        settings = {
          autoupdate = false;
          model = "llamacpp/qwen3.5-9b-q5";
          small_model = "llamacpp/qwen3.5-9b-q5";

          # llama.cpp server on the LAN (OpenAI-compatible API).
          provider.llamacpp = {
            npm = "@ai-sdk/openai-compatible";
            name = "llama.cpp";
            options.baseURL = "http://192.168.178.3:8089/v1";
            models."qwen3.5-9b-q5" = {
              name = "Qwen3.5 9B (Q5)";
              tool_call = true;
              limit = {
                context = 65536;
                output = 8192;
              };
            };
          };
        };
      };

      # Sets JAVA_HOME as well.
      programs.java = {
        enable = true;
        package = pkgs.jdk21;
      };

      home.sessionVariables = {
        EDITOR = "vis";
        VISUAL = "vis";
      };

      xdg.configFile = {
        "vis/visrc.lua".source = ../../dotfiles/vis/visrc.lua;
      }
      // lib.mapAttrs' (name: src: lib.nameValuePair "vis/plugins/${name}" { source = src; }) visPlugins;

      programs.zed-editor = {
        enable = true;
        # The Mac gets Zed as a Homebrew cask (see hosts/mac.nix): nixpkgs often
        # has no cached aarch64-darwin build, so it would compile from source.
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;

        extensions = [
          "nix"
          "toml"
          "tombi"
          "lua"
          "java"
          "kotlin"
        ];

        userSettings = {
          cli_default_open_behavior = "existing_window";
          base_keymap = "JetBrains";

          project_panel.dock = "left";

          telemetry = {
            diagnostics = false;
            metrics = false;
            anthropic_retention = false;
          };

          session.trust_all_worktrees = true;

          theme = {
            mode = "dark";
            light = "One Light";
            dark = "Ayu Dark";
          };

          languages = {
            Nix.language_servers = [
              "nixd"
              "nil"
            ];
            Python.language_servers = [
              "basedpyright"
              "ruff"
            ];
          };

          # Language servers come from nixpkgs instead of Zed's downloads.
          lsp = {
            nixd.binary.path = "${pkgs.nixd}/bin/nixd";
            nil = {
              binary.path = "${pkgs.nil}/bin/nil";
              # Fetch missing flake inputs without asking.
              settings.nix.flake.autoArchive = true;
            };
            rust-analyzer.binary.path = "${pkgs.rust-analyzer}/bin/rust-analyzer";
            tombi.binary.path = "${pkgs.tombi}/bin/tombi";
            lua-language-server.binary.path = "${pkgs.lua-language-server}/bin/lua-language-server";
            basedpyright.binary = {
              path = "${pkgs.basedpyright}/bin/basedpyright-langserver";
              arguments = [ "--stdio" ];
            };
            ruff.binary = {
              path = "${pkgs.ruff}/bin/ruff";
              arguments = [ "server" ];
            };
            jdtls.settings = {
              java_home = "${pkgs.jdk21}/lib/openjdk";
              jdtls_launcher = "${pkgs.jdt-language-server}/bin/jdtls";
              jdk_auto_download = false;
            };
          };
        };

        # Needs the Nix package to wrap; on the Mac, Zed picks these up from the
        # login shell's PATH (home.packages) instead.
        extraPackages = lib.optionals pkgs.stdenv.hostPlatform.isLinux (
          with pkgs;
          [
            nixd
            nil
            nixfmt
            rust-analyzer
            rustc
            cargo
            python3
            nodejs
            # Kotlin's language server is a JVM app downloaded by the extension.
            jdk21
          ]
        );
      };

      programs.git.settings = {
        user = {
          name = "Christoph Keil";
          email = "mail@christoph-keil.com";
        };

        core.editor = "vis";
      };

      home.packages =
        with pkgs;
        [
          vis
          fzf
          ripgrep
          fd
          jq
          gcc
          gnumake
          pkg-config
          rustc
          cargo
          rust-analyzer
          python3
          # On PATH for Claude Code's LSP plugin; Zed uses the store path above.
          basedpyright
          nodejs
          gradle
          nil
          nixfmt
          unzip
        ]
        # The Mac gets the desktop app as a Homebrew cask (see hosts/mac.nix).
        ++ lib.optionals stdenv.hostPlatform.isLinux [ opencode-desktop ];
    };
}
