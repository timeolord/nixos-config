{ config, pkgs, ... }:
let
  token_path = config.sops.secrets.gh-token.path;
  # wraps gh so only gh itself sees the token, instead of exporting it to every shell
  gh_wrapped = pkgs.symlinkJoin {
    name = "gh-wrapped";
    paths = [ pkgs.gh ];
    meta.mainProgram = "gh";
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/gh --run 'if [ -z "''${GH_TOKEN:-}" ] && [ -r "${token_path}" ]; then export GH_TOKEN="$(cat "${token_path}")"; fi'
    '';
  };
in
{
  programs.gh = {
    enable = true;
    package = gh_wrapped;
    settings = {
      # git itself has no github login here except the ssh key, so repos made or cloned with gh have to use it too
      git_protocol = "ssh";
      aliases.co = "pr checkout"; # what gh sets up by itself when it writes its own config
    };
  };

  # personal access token, kept encrypted in the repo and decrypted on activation
  sops.secrets.gh-token = {
    format = "binary";
    sopsFile = ../secrets/gh-token;
    mode = "0400";
  };
}
