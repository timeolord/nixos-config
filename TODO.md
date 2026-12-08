# todo, open work for this repo

The ground truth for planned work. One line per task: `- [ ]` open, `- [x]` done. Remove done items once the change is in `docs/history.md`. Name the folder a task touches so it routes.

## open

- [ ] split `system/config.nix` into topic modules (boot, networking, audio, users, nix, firefox, fonts)
- [ ] `desktop/syspower.css` has a stray "rb" after a rule, check if it is a typo
- [ ] `home/emacs/emacs.el` python eglot hook contains "python-mode.", check it starts eglot
- [ ] the current style runs `nvidia-smi` in waybar on melktogo, which has no nvidia card (`styles/current.nix`, `desktop/waybar.nix`)
- [ ] drop the anki overlay fixes in `flake.nix` (tomlkit wheel, pkg-config, zstd) once nixpkgs carries them
- [ ] drop the aw-core peewee 3.18.3 pin in `flake.nix` once aw-core accepts peewee 4
