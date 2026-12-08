# tools, rebuild and helper commands

One job: commands installed system wide by `default.nix`, plus the project flake templates.

## rebuild-system (`rb`)

Built from `rebuild.sh` with the cache settings of the active generation baked in. It:

1. checks both age keys can decrypt their secrets, offering to restore them from `secrets/age-key.txt.age`
2. `git pull`s, checks the keys again
3. runs `rebuild-preflight.py`, which dry runs the build and asks before any output that was 768 mib or more last time (`REBUILD_SIZE_LIMIT_MIB` changes it, `REBUILD_FORCE_PLAN=1` forces the check). sizes are shared across hosts through `rebuild-size-cache.json`
4. switches `/etc/nixos#$USER`, then commits everything as "updated configs" and pushes once github is reachable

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

`flake-templates/` holds the haskell and python flakes used by fish `flakeinit`.

## check

`fish --no-config -n tools/<name>.fish`, then build the host and run the command after activation.
