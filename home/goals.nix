{ config, lib, ... }:
let
  secret = ../secrets/goals-password;
in
# the password for melkyway.ca/goals. ~/notes/goals-graph/goals.fish publish reads it to encrypt
# the goals graph before pushing it. waits for the secret so the config still builds before there is one
lib.mkIf (builtins.pathExists secret) {
  sops.secrets.goals-password = {
    format = "binary";
    sopsFile = secret;
    mode = "0400";
  };

  home.sessionVariables.GOALS_PASSWORD_FILE = config.sops.secrets.goals-password.path;
}
