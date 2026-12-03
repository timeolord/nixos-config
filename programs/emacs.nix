{ inputs, lib, pkgs, ... }:
let
  emacs_packages = pkgs.emacsWithPackagesFromUsePackage {
    package = pkgs.emacs-unstable-pgtk;
    config = ./emacs.el;
    defaultInitFile = false;
    alwaysEnsure = true;
  };
  # not packaged anywhere, gives org tables their own horizontal scroll
  # source is pinned by the org-table-wrap flake input, bump it with nix flake update org-table-wrap
  org_table_wrap = epkgs: epkgs.trivialBuild {
    pname = "org-table-wrap";
    version = "0-unstable-${inputs.org-table-wrap.shortRev}";
    src = inputs.org-table-wrap;
  };
in
{
  programs.emacs = {
    enable = true;
    # keep one wrapper so theme dependencies reach the compiler
    package = pkgs.emacs-unstable-pgtk;
    extraPackages = epkgs: builtins.filter (package: package != null) emacs_packages.explicitRequires ++ [ (org_table_wrap epkgs) ];
    extraConfig = lib.mkBefore (builtins.readFile ./emacs.el);
  };

  # treemacs needs python3 for its extended and deferred git modes, without
  # it the git status annotations silently break
  home.packages = [ pkgs.python3 ];

  # emacs runs as a daemon so all the init cost is paid once at login,
  # emacsclient frames then open instantly
  services.emacs = {
    enable = true;
    client.enable = true;
    startWithUserSession = "graphical";
  };
}
