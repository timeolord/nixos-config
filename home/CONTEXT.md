# home, home manager config and app modules

One job: the user's environment. `default.nix` holds xdg dirs (lowercase, not created), loose packages, direnv and the state version, and imports one module per app.

| module | does |
|---|---|
| `fish/` | shell, abbreviations (`rb`, `nclean`, `fperm`), prompt, helper functions, fastfetch |
| `emacs/` | pgtk emacs built from the use-package declarations in `emacs.el`, run as a daemon; open frames with `emacsclient -c` |
| `claude.nix` | claude (from the claude-code input) and codex, the shared agent prompt, claude settings, codex config defaults |
| `spelling/` | hunspell and libreoffice, with `en.pws` as the shared word list |
| `strawberry/` | music player, with `strawberry.conf` as the shared settings |
| `git-sync/` | syncs ~/notes, ~/language-learning, ~/activity-data and ~/website, installs `pre-commit` into them |
| `nucleofuge-sync/` | every five minutes rebases ~/nucleofuge onto origin/main and pushes, only when no tracked file is changed and git isnt mid rebase or merge. never commits, so the goals page edits to todo.org come in without breaking atomic commits. a conflicting rebase is aborted and the service fails |
| `activitywatch.nix`, `mpv.nix` | activity tracking, a steam watcher and an mpv logger |
| `anki.nix` | all of anki: preferences, sync login, ankiconnect and ankimorphs with their settings, and OPENROUTER_API_KEY_FILE for the card pipeline in ~/language-learning. preferences and addons are read only in the app, so change them here; window sizes are not remembered. video is decoded on the cpu, hardware decoding aborts anki on nvidia. cards, decks and note types come in through sync. ankimorphs reads its word lists through links into ~/language-learning/_shared/ankimorphs, and a small addon lets the pipeline ask it to sort again |
| `goals.nix` | goals.org: GOALS_PASSWORD_FILE and GOALS_GITHUB_TOKEN_FILE for `~/notes/goals-graph/goals.fish publish`, and on melkmobile the two minute goals-sync service running `todoist.fish`, which reads and writes goals.org on github, not ~/notes. the page reads goals.org from github too, so `goals.fish publish` is only for page changes. the sync needs `secrets/goals-github-token` and `secrets/todoist-token` |
| `ssh/`, `gh.nix` | ssh key and github token from `../secrets`. gh.nix also writes the gh config, which makes gh use ssh for repos, so `gh config set` can not save |
| `trash-folder.nix` | trash-cli, patched to use `~/.local/share/trash`, and `/.trash` for files from other volumes and drives, never to a `.Trash-1000` on the drive, and to keep its copy when a move fails halfway. a daily user timer deletes anything trashed over seven days ago, including what nautilus put there: it only knows the name `Trash`, so that is a link to `trash`. agents are told to use `trash-put` instead of rm |
| `python/startup.py` | python repl prompt, found through PYTHONSTARTUP |
| `discord.nix` | stock discord |
| `thunderbird.nix` | thunderbird with the work account. the account settings are the encrypted `../secrets/thunderbird-account.js`, linked in as user.js, and every folder on the server is shown and checked, subscribed or not, so sent mail is kept on disk too. mail is in ~/.config/thunderbird. sign in to microsoft once on each host. user.js is applied again on every start, so an account added in the app is gone after a restart, add it to the secret instead |
| `tidal.nix` | tidal cycles from nixpkgs `tidal-cycles-full`, `superdirt-start` wrapped in pw-jack, and tidal.el for `.tidal` files in emacs. run `superdirt-start`, then in a `.tidal` buffer `C-c C-s` starts tidal |

## mutable data that flows back into the repo

- spelling: activation merges `en.pws`, the old aspell list and both personal dictionaries; a path unit copies new words back into `home/spelling/en.pws`. removals are not propagated. close libreoffice before rebuilding.
- strawberry: activation copies `strawberry.conf` out as a writable file and a path unit copies local edits back. the repo copy wins on rebuild.
- these paths are hardcoded as `/etc/nixos/home/...`; update the module if the file moves.

## things that bite

- `~/.claude/settings.json` is a writable file. each activation resets only the keys listed in `claude.nix`, anything else, like the level saved by `/effort`, is left to claude and is not shared between hosts. a listed key changed through `/config` or `/model` lasts until the next activation. `hooks` is a listed key, so a hook added to the live file is dropped then; add it in `claude.nix`.
- clone the four git-sync repos before the first activation, the hooks go inside their `.git`.
- home sops uses `~/.config/sops/age/keys.txt`, set in `activitywatch.nix`.
- in emacs, do not wrap an already wrapped emacs; that hid the base16 theme from stylix.
- `fish_greeting` deletes ~/Downloads and ~/null, so avoid starting a configured fish just to inspect things.
