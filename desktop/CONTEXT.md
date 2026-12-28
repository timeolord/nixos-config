# desktop, hyprland session

One job: the graphical session, shared by every host and style.

- `hyprland.nix` (system): ly login, hyprland with xwayland using the pinned upstream package and portal, fcitx5, blueman, electron wayland. it adds `hyprland-home.nix` to the user.
- `hyprland-home.nix` (home): renders palette placeholders in `hyprland.lua`, appends `hosts/<host>/hyprland.lua`, adds a lock binding, and imports the component modules.
- components: `kitty.nix`, `waybar.nix` with `waybar.css`, `scripture.nix` with `scripture.fish` (second bar scrolling a godsays verse every 300s), `dunst.nix`, `fuzzel.nix`, `hyprpaper.nix`, `input-method.nix`, and `syspower.*` for the power menu.
- palettes come from `../styles/render.nix`; styles may override any of this with `lib.mkAfter` or `lib.mkForce`.

## bindings worth knowing

super q kitty, e emacs frame, r fuzzel, c close, v float, f fullscreen, w swap with master, j/l/i/k focus (shift moves, ctrl resizes), a/s/d screenshot output/window/region, m mirrors the focused screen on all others and back, super alt m toggles mouse wheel to left clicks (resets on reload), super alt l locks.

## input methods

fcitx handles english, french (us international with dead keys), chinese pinyin, japanese mozc and turkish q. super space cycles forward, super shift space back; the waybar indicator also cycles on click or scroll. the fcitx clipboard shortcut is cleared so emacs gets ctrl ;. log out and back in after changes.

## check

`Hyprland --verify-config` on the built lua, plus the host evaluation in `../CONTEXT.md`.
