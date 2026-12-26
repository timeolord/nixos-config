# todo, open work for this repo

The ground truth for planned work, kept in two way sync with the github issues by `.github/workflows/todo-sync.yml`. One line per task: `- [ ]` open, `- [x]` done, with its issue number at the end once synced. Write new tasks without a number; the sync opens an issue and adds it. Ticking a line closes its issue and removing a line closes it too. Remove done items once the change is in `docs/history.md`. Name the folder a task touches so it routes.

## open

- [ ] switch melkmobile to brtfs (#5)
- [ ] get more wallpapers (#7)
- [ ] dpi/scaling for melkmobile (#9)
- [ ] sync up activity watch settings and stuff (#13)
- [ ] split `system/config.nix` into topic modules (boot, networking, audio, users, nix, firefox, fonts) (#14)
- [ ] `home/emacs/emacs.el` python eglot hook contains "python-mode.", check it starts eglot (#16)
- [ ] drop the anki overlay fixes in `flake.nix` (tomlkit wheel, pkg-config, zstd) once nixpkgs carries them (#18)
- [ ] drop the aw-core peewee 3.18.3 pin in `flake.nix` once aw-core accepts peewee 4 (#19)
- [ ] make the vespers style change with the time of day (`styles/vespers.nix`) (#20)
- [ ] add word selection to godsays, in its own repo, then update its input in `flake.nix` (#21)
- [ ] set up org babel in emacs (`home/emacs/emacs.el`) (#22)
- [ ] import `system/anki-sync-server.nix` on the dedicated server once there is one, add `secrets/anki-sync-password`, and set the sync url in `home/anki.nix` (#25)
- [ ] set up french anki on melkmobile, syncing its database from the desktop (`home/anki.nix`) (#23)
