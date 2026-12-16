{ inputs, lib, pkgs, ... }:
let
  tidal = pkgs.tidal-cycles-full;
  # scsynth only speaks jack on linux and pipewire offers jack through pw-jack,
  # so shadow the packaged superdirt-start with one that goes through it
  superdirt_start = pkgs.writeShellApplication {
    name = "superdirt-start";
    runtimeInputs = [ pkgs.pipewire.jack ];
    text = ''exec pw-jack ${tidal}/bin/superdirt-start "$@"'';
  };
  # not packaged anywhere, source is pinned by the tidal-completion flake input,
  # bump it with nix flake update tidal-completion
  tidal_completion = epkgs: epkgs.trivialBuild {
    pname = "tidal-completion";
    version = "0-unstable-${inputs.tidal-completion.shortRev}";
    src = inputs.tidal-completion;
    packageRequires = [ epkgs.tidal ];
  };
in
{
  home.packages = [ tidal (lib.hiPrio superdirt_start) ];

  programs.emacs.extraPackages = epkgs: [ epkgs.tidal (tidal_completion epkgs) ];
  # tidal.el looks for ghci and ghc-pkg on PATH when it loads, which the daemon
  # may not have, so point it at the ghc and boot file that come with the package
  programs.emacs.extraConfig = ''
    ;; tidal-completion has no autoloads, so the hook requires it. names come from one
    ;; ghci run and samples from the packaged dirt samples, both cached on the first
    ;; tidal buffer so the daemon does not pay for it at login
    (defun tidal_completion_setup ()
      (require 'tidal-completion)
      (unless tidal-completion-haskell (tidal-completion-init))
      (add-hook 'completion-at-point-functions #'tidal-completion-at-point nil t))

    (use-package tidal
      :mode ("\\.tidal\\'" . tidal-mode)
      :hook (tidal-mode . tidal_completion_setup)
      :init
      (setq tidal-interpreter "${tidal.ghcWithTidal}/bin/ghci")
      (setq tidal-boot-script-path "${tidal.tidalBoot}/share/tidal-cycles/BootTidal.hs")
      (setq tidal-completion-sample-directories '("${tidal.dirt-samples}/quark/Dirt-Samples")))
  '';
}
