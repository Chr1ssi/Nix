@AGENTS.md

# Checks

- Run `nix flake check` before committing.
  It builds `desktop` and `vm` and fails on nixfmt or deadnix findings; `nix fmt` formats.
- The `mac` host is not covered: report darwin changes as unverified.
- After a pushed Splice change, run `scripts/update-splice-chain --push`: it updates the lock,
  runs the checks, commits and pushes. It refuses to run on a dirty working tree.

# Structure

- `import-tree` loads every file under `modules/`, so there is no import list to maintain.
  `git add` new files, otherwise the flake does not see them.
- `dotfiles/claude/` is linked into `~/.claude`: edits apply without a rebuild.
- Hosts, features and packages are described in `README.md`.
