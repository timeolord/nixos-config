{ config, lib, pkgs, userName, ... }:
let
  password = ../secrets/goals-password;
  github_token = ../secrets/goals-github-token;
  todoist_token = ../secrets/todoist-token;
  has = builtins.pathExists;
  goals_graph = "${config.home.homeDirectory}/notes/goals-graph";
  run_fish = "${pkgs.fish}/bin/fish --no-config";
in
# everything around ~/notes/goals.org: the encrypted page at melkyway.ca/goals and the todoist sync.
# goals.org itself is read and written on github with a fine grained token (contents read and write
# on the notes repo only), by the page and the sync alike, so neither can write over the other.
# each part waits for its secrets so the config still builds before there are any
lib.mkMerge [
  (lib.mkIf (has password) {
    sops.secrets.goals-password = {
      format = "binary";
      sopsFile = password;
      mode = "0400";
    };
    home.sessionVariables.GOALS_PASSWORD_FILE = config.sops.secrets.goals-password.path;
  })

  (lib.mkIf (has github_token) {
    sops.secrets.goals-github-token = {
      format = "binary";
      sopsFile = github_token;
      mode = "0400";
    };
    home.sessionVariables.GOALS_GITHUB_TOKEN_FILE = config.sops.secrets.goals-github-token.path;
  })

  (lib.mkIf (has todoist_token) {
    sops.secrets.todoist-token = {
      format = "binary";
      sopsFile = todoist_token;
      mode = "0400";
    };
  })

  # one pass: todoist first, so whatever got checked off there is in goals.org before the page
  # gets redrawn and republished. only melkmobile runs it, two machines would fight over the same
  # todoist tasks. without the todoist token it just publishes
  (lib.mkIf (userName == "melkmobile" && has password && has github_token) {
    systemd.user.services.goals-sync = {
      Unit = {
        Description = "sync goals.org with todoist and republish melkyway.ca/goals";
        After = [ "sops-nix.service" ];
        ConditionPathExists = "${goals_graph}/goals.fish";
      };
      Service = {
        Type = "oneshot";
        Environment = [
          "PATH=${lib.makeBinPath (with pkgs; [ coreutils curl diffutils fish git gnugrep graphviz jq openssh zig_0_17 ])}"
          "GOALS_FONTS=${pkgs.makeFontsConf { fontDirectories = [ pkgs.inter ]; }}"
          "GOALS_PASSWORD_FILE=${config.sops.secrets.goals-password.path}"
          "GOALS_GITHUB_TOKEN_FILE=${config.sops.secrets.goals-github-token.path}"
          "GOALS_PUBLISH_STATE=%S/goals-publish/stamp"
        ] ++ lib.optionals (has todoist_token) [
          "TODOIST_TOKEN_FILE=${config.sops.secrets.todoist-token.path}"
          # the old service's path, so the list of handled check offs carries over
          "TODOIST_STATE=%S/goals-todoist/seen"
        ];
        # the dash lets a todoist outage still publish
        ExecStart = lib.optional (has todoist_token) "-${run_fish} ${goals_graph}/todoist.fish"
          ++ [ "${run_fish} ${goals_graph}/goals.fish latest" ];
        TimeoutStartSec = "6min";
      };
    };

    systemd.user.timers.goals-sync = {
      Unit.Description = "sync goals.org every two minutes";
      Timer = {
        OnStartupSec = "2min";
        OnUnitInactiveSec = "2min";
      };
      Install.WantedBy = [ "timers.target" ];
    };
  })
]
