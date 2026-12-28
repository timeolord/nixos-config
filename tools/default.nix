{ config, lib, pkgs, ... }:
let
  rebuild = pkgs.writeTextFile {
    name = "rebuild-system";
    destination = "/bin/rebuild-system";
    executable = true;
    text = builtins.replaceStrings [ "#!/usr/bin/env fish" ] [ ''
      #!${pkgs.fish}/bin/fish
      set -gx REBUILD_SUBSTITUTERS ${lib.escapeShellArg (lib.concatStringsSep " " config.nix.settings.substituters)}
      set -gx REBUILD_TRUSTED_KEYS ${lib.escapeShellArg (lib.concatStringsSep " " config.nix.settings.trusted-public-keys)}
    '' ] (builtins.readFile ./rebuild.sh);
  };
  # each helper is <name>.fish here plus the packages it needs on PATH, sudo and nix come from the system
  helpers = with pkgs; {
    nix-clean = [ ];
    gparted-root = [ gparted xhost ];
    latex-watch = [ texliveFull ];
    dunst-reload = [ procps notify-desktop ];
    fix-permissions = [ acl ];
    run-ocaml = [ ocaml gcc ];
    toggle-screen-mirroring = [ jq ];
  };
  make_helper = name: deps: pkgs.writers.writeFishBin name
    ("set -p PATH ${lib.makeBinPath deps}\n" + builtins.readFile ./${name}.fish);
in
{
  environment.systemPackages = [ rebuild ] ++ lib.mapAttrsToList make_helper helpers;
}
