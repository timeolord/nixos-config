# system, nixos settings shared by every host

One job: system level behavior that is the same on all machines.

- `config.nix` owns boot (systemd boot, ten generations), networking (networkmanager with openconnect and a mcgill vpn profile, ports 25565 and 4000 open), locale (en_CA, timezone America/New_York), users, graphics, printing, pipewire audio, bluetooth, steam, firefox policy (native dark sites plus a pinned dark reader xpi), fonts, nix settings and caches, garbage collection and the weekly btrfs scrub. it is due to be split into topic modules in a separate change.
- `nvidia.nix` is imported by the hosts with nvidia cards: stable open driver, modesetting, suspend keeps video memory in /var/tmp.
- `anki-sync-server.nix` is the sync server built into anki, reachable only over tailscale. no host imports it until there is a dedicated server. it comes from the same nixpkgs as the desktop app, so update that host along with the others or syncing can stop working.
- `/.trash` is a sticky folder made through tmpfiles, so files on other drives can be trashed, and everything outside of /home on hosts where home is its own volume, like melk-pc. see `home/trash-folder.nix`.
- `bazecor-rules` are udev rules for the dygma keyboard.

## things that bite

- `users.mutableUsers` is false and the password comes from `secrets/user-password`, so `passwd` is undone on activation.
- an activation script reapplies user acls on /etc/nixos so the sync services in `home/` can write here without sudo.
- system git marks /etc/nixos safe and enables the git-sync branch settings.
- the hyprland and codex cachix caches only take effect after activation.
