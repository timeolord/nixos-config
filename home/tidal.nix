{ lib, pkgs, ... }:
let
  tidal = pkgs.tidal-cycles-full;
  # scsynth only speaks jack on linux and pipewire offers jack through pw-jack,
  # so shadow the packaged superdirt-start with one that goes through it
  superdirt_start = pkgs.writeShellApplication {
    name = "superdirt-start";
    runtimeInputs = [ pkgs.pipewire.jack ];
    text = ''exec pw-jack ${tidal}/bin/superdirt-start "$@"'';
  };
in
{
  home.packages = [ tidal (lib.hiPrio superdirt_start) ];

  programs.emacs.extraPackages = epkgs: [ epkgs.tidal ];
  # tidal.el looks for ghci and ghc-pkg on PATH when it loads, which the daemon
  # may not have, so point it at the ghc and boot file that come with the package
  programs.emacs.extraConfig = ''
    (use-package tidal
      :mode ("\\.tidal\\'" . tidal-mode)
      :init
      (setq tidal-interpreter "${tidal.ghcWithTidal}/bin/ghci")
      (setq tidal-boot-script-path "${tidal.tidalBoot}/share/tidal-cycles/BootTidal.hs"))
  '';
}
