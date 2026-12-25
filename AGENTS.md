# nixos config, entry file

NixOS and Home Manager configuration for melk-pc, melkmobile, melk-lab, melktogo, melk-vm and melk-parents, built from one flake. The hostname and user name are the same on each machine. This file only routes; facts live in the folder they describe.

## where things live

| path | holds | read first |
|---|---|---|
| `flake.nix` | inputs, overlays, host and package outputs | `CONTEXT.md` |
| `hosts/<host>/` | one machine: host module, hardware, monitor lua | `hosts/CONTEXT.md` |
| `system/` | nixos settings shared by every host | `system/CONTEXT.md` |
| `home/` | home manager settings and one module per app | `home/CONTEXT.md` |
| `desktop/` | hyprland, waybar, launcher, notifications, input methods | `desktop/CONTEXT.md` |
| `styles/` | stylix profiles (current, vespers) | `styles/CONTEXT.md` |
| `skills/` | agent skills linked into claude and codex | `skills/CONTEXT.md` |
| `tools/` | rebuild-system and the packaged helper commands | `tools/CONTEXT.md` |
| `secrets/` | sops encrypted secrets and the wrapped age key | `secrets/CONTEXT.md` |
| `wallpapers/` | paintings used by the styles | `wallpapers/README.md` |
| `TODO.md` | open work, the ground truth for what is planned, synced with github issues | when picking up or finishing a task |
| `.github/` | the TODO.md and issues sync workflow | `.github/CONTEXT.md` |
| `docs/history.md` | dated change log with verification details | only when digging into past changes |
| `README.md` | manual recovery and fresh install steps for the owner | when bootstrapping or recovering |

## where to go for a task

- change one app: `home/<app>` and `home/CONTEXT.md`
- change one machine: `hosts/<host>/`
- change shared system behavior: `system/config.nix`
- change the look: `styles/`, the desktop layout and bindings: `desktop/`
- add a secret: `secrets/CONTEXT.md`
- add an agent skill: `skills/CONTEXT.md`

## rules for every change

- system and setting changes must be reproducible and controlled by nixos: make them in this repo through a nixos or home manager module, never by editing the live file or running a one off command. if a setting has no module yet, add one; if it can not be managed, say so before changing it
- read the `CONTEXT.md` of the folder you touch before editing, and update it when behavior or conventions change there
- when a change is done, append a short dated entry to `docs/history.md` with what was verified, and tick or remove its line in `TODO.md`
- work found but not done goes into `TODO.md`
- check `git status` before and after work; the spelling and strawberry sync services write tracked files in the background
- new files must be `git add`ed before the flake can see them
- evaluate every host for shared changes, the commands are in `CONTEXT.md`; never activate a system unless asked
- do not add a devShell, formatter output or `.envrc` to this repo; it must rebuild without direnv
- user preferences come from `home/claude.nix`: fish, lowercase informal comments without dashes, snake_case functions
