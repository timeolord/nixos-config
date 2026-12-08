# styles, stylix profiles

One job: palette, fonts, cursor, wallpaper and per app theming, switchable per host.

- `default.nix` registers profiles in `profiles`, defines `style.name`, and sets shared stylix defaults. autoEnable is off; only fonts, hyprpaper, and for new profiles gtk, qt, kitty and emacs are on.
- `selected.nix` is the default profile name, currently `"vespers"`. a host can set `style.name` itself.
- `render.nix` fills palette and font placeholders in lua, css and fish sources.
- `current.nix` is the original purple and pink desktop with its app exceptions (catppuccin gtk and kvantum, doom one, sonic cursor).
- `vespers.nix` plus `vespers/` is the victorian text mode style: walnut and gold palette, unicode vga at 21pt, flat square ui, themed ly, waybar, firefox, emacs, fish prompt and power menu, and latin labels.

## vespers screen filter

A sixteen colour screen shader, on by default in dithered mode on physical hosts with graphics, off on qemu guests. super shift f12 toggles it; `vespers_filter on|off|dither|status` controls it from a shell. override with `style.vespers.filter.enable` in a host.

## adding a profile

1. add `styles/<name>.nix`, wrapping everything in `lib.mkIf (config.style.name == "<name>")` and giving it `stylix.image` and `stylix.base16Scheme`
2. add `<name> = ./<name>.nix;` to `profiles` in `default.nix`, then set `selected.nix` or a host's `style.name`
3. `git add styles`, rebuild, then log out and restart the emacs daemon

Wallpapers are referenced as `../wallpapers/<file>`; sources are in `../wallpapers/README.md`.
