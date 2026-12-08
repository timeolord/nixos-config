# secrets, sops encrypted files

One job: every secret, encrypted for the single age recipient in `../.sops.yaml`.

| file | used by | lands at |
|---|---|---|
| `user-password` | `system/config.nix` | login password hash |
| `id_rsa` | `home/ssh` | ~/.ssh/id_rsa, mode 0400 |
| `aw-watcher-steam.toml` | `home/activitywatch.nix` | steam watcher config |
| `gh-token` | `home/gh.nix` | GH_TOKEN for gh only, never the shell env |
| `age-key.txt.age` | bootstrap | the age identity, wrapped with a passphrase |

The system key lives at /var/lib/sops-nix/key.txt (root fs, needed before /home mounts), the home key at ~/.config/sops/age/keys.txt. Restoring them is in `../README.md`.

## editing and adding

Run from the repo root so `.sops.yaml` is found.

- edit: `sops secrets/<file>`
- add: create it with sops under `secrets/`, declare it with `sops.secrets` in the module that uses it (`home/activitywatch.nix` is an example), and `git add` it
- github token: make a classic token with repo, read:org and gist, then
  `read -s -P "token: " t; printf %s $t | sops encrypt --input-type binary --output-type binary --filename-override secrets/gh-token /dev/stdin > secrets/gh-token; set -e t`
- password: `mkpasswd -m yescrypt | tr -d '\n' > secrets/user-password; sops encrypt --in-place secrets/user-password`

Never commit a plaintext key or decrypted secret, and never print secret values in notes or reports.
