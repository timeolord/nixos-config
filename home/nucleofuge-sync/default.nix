{ config, lib, pkgs, ... }:
let
  repo = "${config.home.homeDirectory}/nucleofuge";
in
# keeps ~/nucleofuge pushed to github and pulls in what the goals page writes to todo.org there.
# unlike git-sync it never commits, it only rebases and pushes while the work tree is clean,
# so commits stay atomic. see sync.fish
{
  systemd.user.services.nucleofuge-sync = {
    Unit = {
      Description = "pull and push ~/nucleofuge when its work tree is clean";
      ConditionPathExists = "${repo}/.git";
    };
    Service = {
      Type = "oneshot";
      Environment = [ "PATH=${lib.makeBinPath (with pkgs; [ coreutils git openssh ])}" ];
      ExecStart = "${pkgs.fish}/bin/fish --no-config ${./sync.fish} ${repo}";
      TimeoutStartSec = "5min";
    };
  };

  systemd.user.timers.nucleofuge-sync = {
    Unit.Description = "sync ~/nucleofuge every five minutes";
    Timer = {
      OnStartupSec = "3min";
      OnUnitInactiveSec = "5min";
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
