# hosts, one folder per machine

One job: everything that differs between machines.

Each `hosts/<host>/` holds `default.nix` (host module), `hardware.nix` (generated hardware config) and `hyprland.lua` (monitors and env, appended to `desktop/hyprland.lua`). melk-parents runs xfce, so it has no `hyprland.lua`. Shared nvidia settings live in `system/nvidia.nix`.

| host | cpu | gpu | root | notes |
|---|---|---|---|---|
| melk-pc | amd | nvidia | btrfs | snapper on / and /home, three monitors |
| melkmobile | amd | nvidia | ext4 | lid switch ignored, yt6801 ethernet driver, three monitors |
| melktogo | intel | none | ext4 | swap partition, preferred internal display |
| melk-vm | qemu | virgl | ext4 | windows hosted vm, see `melk-vm/CONTEXT.md` |
| melk-parents | intel | intel hd 4000 | btrfs | asus k56ca, one pool on the 750 GB hard drive with the 24 GB ssd as its cache, stands alone without the shared layers, see `melk-parents/CONTEXT.md` |

## melk-pc storage

btrfs subvolumes `@` /, `@home` /home, `@nix` /nix, `@log` /var/log, `@snapshots` /.snapshots, all zstd and noatime. snapper takes a timeline snapshot every minute; cleanup every 10 minutes keeps the last hour, then 24 hourly, 7 daily and 4 weekly. fstab pins `subvol=@`, so `snapper rollback` does nothing here; the restore procedure is in `README.md`. the shared weekly btrfs scrub in `system/config.nix` targets / on every host where it is btrfs.

## adding a host

1. install onto a btrfs root, the default for new hosts; the shared weekly scrub in `system/config.nix` already covers it. then make `hosts/<name>/` with the three files, copying `hardware.nix` from `nixos-generate-config`
2. add the name to `userNames` in `flake.nix`
3. `git add hosts/<name>` and evaluate it (commands in `../CONTEXT.md`)
