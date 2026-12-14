# home, home manager config and app modules

One job: the user's environment. `default.nix` holds xdg dirs (lowercase, not created), loose packages, direnv and the state version, and imports one module per app.

| module | does |
|---|---|
| `fish/` | shell, abbreviations (`rb`, `nclean`, `fperm`), prompt, helper functions, fastfetch, `flakeinit` using `tools/flake-templates` |
| `emacs/` | pgtk emacs built from the use-package declarations in `emacs.el`, run as a daemon; open frames with `emacsclient -c` |
| `claude.nix` | claude and codex, the shared agent prompt, claude settings, codex config defaults |
| `spelling/` | hunspell and libreoffice, with `en.pws` as the shared word list |
| `strawberry/` | music player, with `strawberry.conf` as the shared settings |
| `git-sync/` | syncs ~/notes, ~/language-learning, ~/activity-data and ~/website, installs `pre-commit` into them |
| `activitywatch.nix`, `mpv.nix` | activity tracking, a steam watcher and an mpv logger |
| `anki.nix` | anki with spacy and the french model |
| `todoist.nix` | syncs ~/notes/goals.org with todoist every five minutes, on melkmobile only, once `secrets/todoist-token` exists. the script is `~/notes/goals-graph/todoist.fish` |
| `goals.nix` | sets GOALS_PASSWORD_FILE for `~/notes/goals-graph/goals.fish publish`, which encrypts the goals graph for melkyway.ca/goals. off until `secrets/goals-password` exists |
| `ssh/`, `gh.nix` | ssh key and github token from `../secrets` |
| `python/startup.py` | python repl prompt, found through PYTHONSTARTUP |
| `discord.nix` | stock discord |

## mutable data that flows back into the repo

- spelling: activation merges `en.pws`, the old aspell list and both personal dictionaries; a path unit copies new words back into `home/spelling/en.pws`. removals are not propagated. close libreoffice before rebuilding.
- strawberry: activation copies `strawberry.conf` out as a writable file and a path unit copies local edits back. the repo copy wins on rebuild.
- these paths are hardcoded as `/etc/nixos/home/...`; update the module if the file moves.

## things that bite

- `~/.claude/settings.json` is a read only link built by `claude.nix`, so changes made through `/config` or `/model` do not stick. edit the module instead.
- clone the four git-sync repos before the first activation, the hooks go inside their `.git`.
- home sops uses `~/.config/sops/age/keys.txt`, set in `activitywatch.nix`.
- in emacs, do not wrap an already wrapped emacs; that hid the base16 theme from stylix.
- `fish_greeting` deletes ~/Downloads and ~/null, so avoid starting a configured fish just to inspect things.
