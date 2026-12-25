# flake, how the hosts are assembled

One job: `flake.nix` turns the folders into systems and packages.

## how it fits together

- `userNames` lists the physical hosts; melk-vm and melk-parents are added separately, and melk-parents is only its own folder. every other system is `system/config.nix`, `tools`, stylix plus `styles/`, `desktop/hyprland.nix`, `hosts/<host>`, home manager with `home/` for the user, and system sops. `hosts/<host>/hardware.nix` is added except for isos.
- `inputs` and `userName` are passed to both the nixos and home manager layers. home manager shares system packages and overlays and uses the backup extension `backup`.
- the overlays apply emacs-overlay and godsays globally, plus local fixes: anki gets the tomlkit wheel, pkg-config and zstd; aw-qt gets split wrapper args; aw-core gets peewee 3.18.3. drop each fix once nixpkgs carries it.
- the root nixpkgs input is `nixpkgs_3` in `flake.lock`; hyprland and codex have their own nixpkgs nodes.
- stylix, nixpkgs and home manager should be updated together.

## outputs

- `nixosConfigurations.<host>` for all six hosts
- `packages.x86_64-linux.<host>-iso`, an install iso without the hardware module
- opt in toolchains: `rust-nightly`, `zig-nightly`, `ghc-development` (ghc915 from haskell.nix), `codex-latest`. use them with `nix shell .#rust-nightly`; update with `nix flake update rust-overlay zig-overlay haskell-nix codex`.
- claude code comes from `sadjow/claude-code-nix`, following the root nixpkgs, installed by `home/claude.nix`. update with `nix flake update claude-code`. haskell.nix may build planning tools during evaluation.

## check

Evaluate every host for shared changes, or the touched host otherwise:

```fish
for h in melktogo melk-pc melk-lab melkmobile melk-vm melk-parents
    nix eval --no-write-lock-file --raw .#nixosConfigurations.$h.config.system.build.toplevel.drvPath
end
```

Build without activating: `nix build --no-link --no-write-lock-file .#nixosConfigurations.<host>.config.system.build.toplevel`. A build does not prove desktop behavior, secret activation or hardware at runtime.
