# melk-parents, the laptop for my parents

One job: a small, fast, windows like desktop in simplified chinese with firefox, vlc and qbittorrent.

It stands alone. `flake.nix` builds it from this folder only, without `system/`, `home/`, `styles/`, `desktop/`, `tools/`, sops or the overlays, since those carry personal settings and secrets. The few settings it has in common with `system/config.nix` are repeated in `default.nix` until that file is split into topic modules.

| file | holds |
|---|---|
| `default.nix` | language and pinyin, user, sound, firefox, apps, disk saving |
| `xfce-desktop.nix` | xfce, automatic login, icons, and where the xml files below land |
| `xfce4-*.xml`, `xfwm4.xml`, `xsettings.xml` | system wide defaults, one file per xfce settings channel, named after the channel |
| `hardware.nix` | boot loader, drivers and disks |

## things that bite

- never put the age key on this machine, it decrypts every secret in the repo. the login password is set by hand with `passwd`, which sticks because users are mutable here.
- `rb` is not installed. there are no automatic updates on purpose, so firefox gets no security fixes between visits.
- the taskbar layout in `xfce4-panel.xml` is locked, so it only changes there. never lock the whole channel: the app buttons save themselves on start and retry several times a second when refused. everything else is a default and local changes in ~/.config/xfce4 win over them.
- all storage is one btrfs filesystem on the hard drive, with the whole ssd as a bcache cache in front of it. a dead ssd costs only speed: `start-pool-without-cache` starts the pool without it. a dead hard drive takes everything, so back up anything that matters.
- the first start of an app after an install or update is slow, later ones come from the cache. `cat /sys/block/bcache0/bcache/stats_total/cache_hit_ratio` shows how well it works.
- the downloads folder has copy on write turned off for torrents, so files there are not compressed.
- qbittorrent, vlc and the taskbar spacing get starter settings from `default.nix` through tmpfiles, only when they have none. changing them there does nothing once the file exists, delete its file in ~/.config first.
- the graphics chip only decodes h264, so `hardware.nix` turns vp9 and av1 off in firefox.
- online pinyin is off, it sends what is typed to a web service.

## updating on a visit

```sh
sudo git -C /etc/nixos pull
sudo nixos-rebuild switch
sudo nix-collect-garbage --delete-older-than 30d
```

The versions come from `flake.lock`, so push a tested `nix flake update` first.

## installing

The laptop is an asus k56ca: i7 3517u, 6 GB of memory, a 24 GB ssd and a 750 GB hard drive. Install from a stock nixos usb over ssh:

1. hard drive: a 1 GB fat boot partition labelled `PARENTSBOOT`, then one partition with the rest.
2. `make-bcache --wipe-bcache -B <second partition> -C <whole ssd>`, then `mkfs.btrfs -L parents-root /dev/bcache0`. leave the cache in writethrough, the fallback in `hardware.nix` relies on it.
3. mount the root at /mnt and boot at /mnt/boot, then copy the built system straight there, it does not fit in the memory of the live system: `nix copy --no-check-sigs --to "ssh-ng://root@<ip>?remote-store=/mnt" <system>`
4. `nixos-install --system <system> --root /mnt --no-root-passwd --no-channel-copy`
5. clone the repo to /mnt/etc/nixos over https as root and copy the wifi profile from /etc/NetworkManager/system-connections
6. set the password with `nixos-enter --root /mnt -c 'passwd melk-parents'`

## check

Evaluate it with the loop in `../../CONTEXT.md`. Panel, pinyin or firefox changes need a look in a virtual machine, an evaluation does not show them.
