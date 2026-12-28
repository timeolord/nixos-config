# tools, rebuild and helper commands

One job: commands installed system wide by `default.nix`.

## rebuild-system (`rb`)

Built from `rebuild.sh` with the cache settings of the active generation baked in. It:

1. checks both age keys can decrypt their secrets, offering to restore them from `secrets/age-key.txt.age`
2. fast forward only `git pull`s (so a rewritten upstream never merges back), checks the keys again
3. switches `/etc/nixos#$USER`, then commits everything as "updated configs" and pushes once github is reachable

On a fresh machine before the first activation, run the source directly: `fish tools/rebuild.sh`.

## helpers

Each `<name>.fish` here becomes a command; its runtime packages are listed in `helpers` in `default.nix`.

| command | does |
|---|---|
| `nix-clean` (`nclean`) | deletes old generations for root and user, optimises the store |
| `fix-permissions` (`fperm`) | reapplies the /etc/nixos acl by hand; activation normally does this |
| `gparted-root` | grants root x access and starts gparted |
| `latex-watch` | `latexmk` continuously in the current dir; emacs calls it |
| `dunst-reload` | restarts dunst and sends test notifications |
| `run-ocaml` | compiles an ocaml script in a temp dir and runs it with the remaining arguments, str and unix are linked in |
| `toggle-screen-mirroring` | shows the focused screen on every other screen, or goes back to separate screens with each workspace where it was; super m calls it |

## check

`fish --no-config -n tools/<name>.fish`, then build the host and run the command after activation.
