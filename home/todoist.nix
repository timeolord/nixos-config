{ config, lib, pkgs, userName, ... }:
let
  secret = ../secrets/todoist-token;
  goals_graph = "${config.home.homeDirectory}/notes/goals-graph";
in
# only one machine syncs, two with out of date notes would fight over the same tasks.
# it also waits for the token, so the config still builds before there is one
lib.mkIf (userName == "melkmobile" && builtins.pathExists secret) {
  sops.secrets.todoist-token = {
    format = "binary";
    sopsFile = secret;
    mode = "0400";
  };

  # sends what can be done now in ~/notes/goals.org to todoist, and marks what got checked
  # off there as done. the script lives in the notes repo next to the graph it shares code with
  systemd.user.services.goals-todoist = {
    Unit = {
      Description = "sync goals.org with todoist";
      After = [ "sops-nix.service" ];
      ConditionPathExists = "${goals_graph}/todoist.fish";
    };
    Service = {
      Type = "oneshot";
      Environment = [
        "PATH=${lib.makeBinPath (with pkgs; [ coreutils curl diffutils fish gnugrep jq zig_0_17 ])}"
        "TODOIST_TOKEN_FILE=${config.sops.secrets.todoist-token.path}"
        "TODOIST_STATE=%S/goals-todoist/seen"
      ];
      ExecStart = "${pkgs.fish}/bin/fish --no-config ${goals_graph}/todoist.fish";
      TimeoutStartSec = "3min";
    };
  };

  systemd.user.timers.goals-todoist = {
    Unit.Description = "sync goals.org with todoist every five minutes";
    Timer = {
      OnStartupSec = "2min";
      OnUnitInactiveSec = "5min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
