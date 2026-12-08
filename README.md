# recovery and fresh install

Manual steps for when things are broken or a machine is new. Day to day layout and conventions are in `AGENTS.md` and each folder's `CONTEXT.md`.

## fresh install

1. Boot a NixOS installer. `nix build .#<host>-iso` on a working machine gives one with this config already in it, otherwise use the stock iso.
2. Partition, mount at /mnt and run `nixos-generate-config --root /mnt`.
3. Clone this repo (it is public, so https works without keys) and give your user access:

   ```fish
   sudo mv /mnt/etc/nixos /mnt/etc/nixos.generated
   sudo git clone https://github.com/timeolord/nixos-config /mnt/etc/nixos
   ```

4. Known host: replace `hosts/<host>/hardware.nix` with the generated `hardware-configuration.nix` if the disks changed. New host: follow "adding a host" in `hosts/CONTEXT.md`. Either way `git add` the result, since the flake ignores untracked files.
5. Install: `sudo nixos-install --flake /mnt/etc/nixos#<host>`. The login password comes from `secrets/user-password`, which needs the system age key, so restore it into `/mnt/var/lib/sops-nix/key.txt` first (next section, with `/mnt` in front of the path).
6. Reboot and log in. Restore the home age key (next section), then run `sudo nixos-rebuild switch --flake /etc/nixos#<host>` so home manager can place the ssh key. After that, clone the four synced repos so git-sync can install its hooks:

   ```fish
   for r in notes language-learning activity-data
       git clone git@github.com:timeolord/$r.git ~/$r
   end
   git clone git@github.com:timeolord/timeolord.github.io.git ~/website
   ```

7. Switch this repo to ssh so `rb` can push: `git -C /etc/nixos remote set-url origin git@github.com:timeolord/nixos-config.git`, then run `rb` once more so the sync hooks land in the new clones.

The installer may not have git or age; get them with `nix-shell -p git age`.

## restoring the age keys

Every secret decrypts with one age key, stored here as `secrets/age-key.txt.age` behind a passphrase. It has to be in two places. `rb` offers to do this when a key is missing; by hand:

```fish
# system key, on the root fs because the password is decrypted before /home mounts
sudo mkdir -p /var/lib/sops-nix
age -d secrets/age-key.txt.age | sudo tee /var/lib/sops-nix/key.txt > /dev/null
sudo chmod 400 /var/lib/sops-nix/key.txt

# home key, for the ssh key, github token and steam watcher
mkdir -p ~/.config/sops/age
age -d secrets/age-key.txt.age > ~/.config/sops/age/keys.txt
```

Never commit either plaintext key. Editing and adding secrets is in `secrets/CONTEXT.md`.

## a rebuild broke something

- `rb` retries a failed switch with `--show-trace` and does not commit; read the trace, fix, rerun.
- Bad generation that still boots: `sudo nixos-rebuild switch --rollback`.
- Does not boot or no desktop: pick an older generation in the systemd boot menu (ten are kept), then roll back from there.
- `nix-clean` deletes every old generation, so do not run it while unsure about the current one.
- Build without touching the running system: `nix build --no-link --no-write-lock-file .#nixosConfigurations.<host>.config.system.build.toplevel`.
- `rb` itself broken: run the source copy, `fish /etc/nixos/tools/rebuild.sh`, or plain `sudo nixos-rebuild switch --flake /etc/nixos#<host>`.

## locked out

The password is declarative, so `passwd` gets reverted on the next activation. A wrong or undecryptable `user-password` locks you out: boot an older generation, then either restore the system age key or set a new password:

```fish
mkpasswd -m yescrypt | tr -d '\n' > secrets/user-password
sops encrypt --in-place secrets/user-password
```

Root has no password; use sudo from wheel.

## melk-pc btrfs snapshots

Snapshots are read only at `/.snapshots/<n>/snapshot` and `/home/.snapshots/<n>/snapshot`. Inspect them:

```fish
snapper -c home list
snapper -c home status 42..0
snapper -c home diff 42..0 /home/melk-pc/notes.txt
```

Restoring single files works live:

```fish
cp -a --reflink=auto /home/.snapshots/42/snapshot/melk-pc/notes.txt ~/notes.txt
sudo snapper -c home undochange 42..0 /home/melk-pc/project
```

`undochange n..0` reapplies snapshot n onto the live filesystem; drop the path to revert everything.

Rolling back a whole subvolume is manual, because fstab pins `subvol=@` and `snapper rollback` has no effect. Do it from a live usb. Root:

```fish
mount -o subvolid=5 /dev/disk/by-uuid/850071b5-beef-4929-8fa4-3b88433f9316 /mnt
mv /mnt/@ /mnt/@.broken
btrfs subvolume snapshot /mnt/@snapshots/<n>/snapshot /mnt/@
umount /mnt; and reboot
```

Home, whose snapshots are nested inside `@home`:

```fish
mount -o subvolid=5 /dev/disk/by-uuid/850071b5-beef-4929-8fa4-3b88433f9316 /mnt
mv /mnt/@home /mnt/@home.broken
btrfs subvolume snapshot /mnt/@home.broken/.snapshots/<n>/snapshot /mnt/@home
btrfs subvolume create /mnt/@home/.snapshots
umount /mnt; and reboot
```

Keep the `.broken` subvolume until the restore is confirmed, then `btrfs subvolume delete` it. Home snapshots need `/home/.snapshots` to exist.

## the windows vm

Setup, bootstrap and its differences are in `hosts/melk-vm/CONTEXT.md`.
