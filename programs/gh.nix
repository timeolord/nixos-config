{ config, pkgs, ... }:
let
  token_path = config.sops.secrets.gh-token.path;
  # wraps gh so only gh itself sees the token, instead of exporting it to every shell
  gh_wrapped = pkgs.symlinkJoin {
    name = "gh-wrapped";
    paths = [ pkgs.gh ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/gh --run 'if [ -z "''${GH_TOKEN:-}" ] && [ -r "${token_path}" ]; then export GH_TOKEN="$(cat "${token_path}")"; fi'
    '';
  };
in
{
  home.packages = [ gh_wrapped ];

  # personal access token, kept encrypted in the repo and decrypted on activation
  sops.secrets.gh-token = {
    format = "binary";
    sopsFile = ../secrets/gh-token;
    mode = "0400";
  };
}
