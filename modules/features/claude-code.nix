{ ... }:

{
  # Extends the development Home Manager module, which already enables
  # programs.claude-code, so hosts need no change.
  flake.modules.homeManager.development =
    { config, pkgs, ... }:
    let
      cfg = config.programs.claude-code;

      repo =
        if pkgs.stdenv.hostPlatform.isDarwin then
          "${config.home.homeDirectory}/nix"
        else
          "${config.home.homeDirectory}/Projects/nixos";

      # Out-of-store links: Claude Code (/memory, agent edits) writes these files
      # in place, and the edits show up as changes in this repository.
      link = path: config.lib.file.mkOutOfStoreSymlink "${repo}/dotfiles/claude/${path}";
    in
    {
      programs.claude-code = {
        # The app writes settings.json itself (per-model settings, theme), so it
        # stays a writable file. Declared keys are merged in on every switch and
        # win; keys removed here are not removed from the file.
        mutableSettings = true;

        settings = {
          model = "opusplan";
          # outputStyle is left to the app: it gets switched per task.

          env.CLAUDE_CODE_SUBAGENT_MODEL = "haiku";
          fallbackModel = [
            "sonnet"
            "haiku"
          ];
          advisorModel = "opus";
          autoCompactWindow = 500000;

          enabledPlugins = {
            "rust-analyzer-lsp@claude-plugins-official" = true;
            "basedpyright-lsp@local" = true;
          };

          extraKnownMarketplaces = {
            claude-plugins-official.source = {
              source = "git";
              url = "https://github.com/anthropics/claude-plugins-official.git";
            };
            local.source = {
              source = "directory";
              path = "${cfg.configDir}/local-plugins";
            };
          };

          permissions = {
            deny = [
              "Read(**/.env)"
              "Read(**/.env.*)"
              "Read(~/.ssh/**)"
              "Read(~/.gnupg/**)"
              "Read(~/.claude/.credentials.json)"
              "Edit(~/.ssh/**)"
              "Edit(~/.claude/.credentials.json)"
            ];
            allow = [
              "Bash(git status:*)"
              "Bash(git diff:*)"
              "Bash(git log:*)"
              "Bash(git show:*)"
              "Bash(cargo check:*)"
              "Bash(cargo clippy:*)"
              "Bash(cargo fmt --check:*)"
              "Bash(ruff check:*)"
              "Bash(ruff format --check:*)"
            ];
          };
        };
      };

      home.file = {
        "${cfg.configDir}/CLAUDE.md".source = link "CLAUDE.md";
        "${cfg.configDir}/agents".source = link "agents";
        "${cfg.configDir}/local-plugins".source = link "local-plugins";
      };
    };
}
