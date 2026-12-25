# todo, open work for this repo

The ground truth for planned work, kept in two way sync with the github issues by `.github/workflows/todo-sync.yml`. One line per task: `- [ ]` open, `- [x]` done, with its issue number at the end once synced. Write new tasks without a number; the sync opens an issue and adds it. Ticking a line closes its issue and removing a line closes it too. Remove done items once the change is in `docs/history.md`. Name the folder a task touches so it routes.

## open

- [ ] should btrfs be in the config? or in melk-pc only (#4)
- [ ] switch melkmobile to brtfs (#5)
- [ ] get more wallpapers (#7)
- [ ] create a new better portable iso that is way more minimal, but still contains all the stuff we need to fix our pc in case. (#8)
- [ ] dpi/scaling for melkmobile (#9)
- [ ] get rid of melk lab (#11)
- [ ] get rid of flake templates (#12)
- [ ] sync up activity watch settings and stuff (#13)
- [ ] split `system/config.nix` into topic modules (boot, networking, audio, users, nix, firefox, fonts) (#14)
- [ ] `desktop/syspower.css` has a stray "rb" after a rule, check if it is a typo (#15)
- [ ] `home/emacs/emacs.el` python eglot hook contains "python-mode.", check it starts eglot (#16)
- [ ] the current style runs `nvidia-smi` in waybar on melktogo, which has no nvidia card (`styles/current.nix`, `desktop/waybar.nix`) (#17)
- [ ] drop the anki overlay fixes in `flake.nix` (tomlkit wheel, pkg-config, zstd) once nixpkgs carries them (#18)
- [ ] drop the aw-core peewee 3.18.3 pin in `flake.nix` once aw-core accepts peewee 4 (#19)
- [ ] make the vespers style change with the time of day (`styles/vespers.nix`) (#20)
- [ ] add word selection to godsays, in its own repo, then update its input in `flake.nix` (#21)
- [ ] set up org babel in emacs (`home/emacs/emacs.el`) (#22)
- [ ] set up french anki on the laptop, syncing its database from the desktop (`home/anki.nix`) (#23)
- [ ] install melk-parents on the laptop over ssh (`hosts/melk-parents/CONTEXT.md`) (#24)
