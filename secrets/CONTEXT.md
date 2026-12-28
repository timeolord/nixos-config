# secrets, sops encrypted files

One job: every secret, encrypted for the single age recipient in `../.sops.yaml`.

| file | used by | lands at |
|---|---|---|
| `user-password` | `system/config.nix` | login password hash |
| `id_rsa` | `home/ssh` | ~/.ssh/id_rsa, mode 0400 |
| `aw-watcher-steam.toml` | `home/activitywatch.nix` | steam watcher config |
| `gh-token` | `home/gh.nix` | GH_TOKEN for gh only, never the shell env |
| `todoist-token` | `home/goals.nix` | todoist api token for the goals.org sync on melkmobile |
| `goals-password` | `home/goals.nix` | password for the encrypted page at melkyway.ca/goals |
| `goals-github-token` | `home/goals.nix` | fine grained github token, contents read and write on timeolord/notes only, for the goals page and the todoist sync |
| `openrouter-api-key` | `home/anki.nix` | openrouter key for the card pipeline in ~/language-learning, read through OPENROUTER_API_KEY_FILE |
| `anki-sync-username`, `anki-sync-key` | `home/anki.nix` | ankiweb login for anki, the key is not the password |
| `anki-sync-password` | `system/anki-sync-server.nix` | password for the self hosted sync server, only needed once a host imports it |
| `thunderbird-account.js` | `home/thunderbird.nix` | thunderbird account settings, encrypted because they hold the work address. no password or login token |
| `age-key.txt.age` | bootstrap | the age identity, wrapped with a passphrase |

The system key lives at /var/lib/sops-nix/key.txt (root fs, needed before /home mounts), the home key at ~/.config/sops/age/keys.txt. Restoring them is in `../README.md`.

## editing and adding

Run from the repo root so `.sops.yaml` is found.

- edit: `sops secrets/<file>`
- add: create it with sops under `secrets/`, declare it with `sops.secrets` in the module that uses it (`home/activitywatch.nix` is an example), and `git add` it
- github token: make a classic token with repo, read:org and gist, then
  `read -s -P "token: " t; printf %s $t | sops encrypt --input-type binary --output-type binary --filename-override secrets/gh-token /dev/stdin > secrets/gh-token; set -e t`
- todoist token: copy it from todoist's settings under integrations, developer, then the same command with `secrets/todoist-token` in place of both `secrets/gh-token`s
- goals page password: the gh token command with `secrets/goals-password` in place of both `secrets/gh-token`s, at least 16 characters
- goals github token: make a fine grained token on github with only timeolord/notes and contents read and write, then the gh token command with `secrets/goals-github-token`
- openrouter key: the gh token command with `secrets/openrouter-api-key` in place of both `secrets/gh-token`s
- anki sync server password: the gh token command with `secrets/anki-sync-password`
- password: `mkpasswd -m yescrypt | tr -d '\n' > secrets/user-password; sops encrypt --in-place secrets/user-password`

Never commit a plaintext key or decrypted secret, and never print secret values in notes or reports.
