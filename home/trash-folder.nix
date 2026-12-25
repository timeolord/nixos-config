{ pkgs, ... }:
# trash-put moves files to ~/.local/share/Trash, or to /.Trash when they are on another volume than home.
# the shared prompt in claude.nix tells agents to use it instead of rm
{
  home.packages = [ pkgs.trash-cli ];

  systemd.user.services.trash-folder-cleanup = {
    Unit.Description = "delete files that have been in the trash for over seven days";
    Service = {
      Type = "oneshot";
      ExecStart = "${pkgs.trash-cli}/bin/trash-empty -f 7";
    };
  };

  systemd.user.timers.trash-folder-cleanup = {
    Unit.Description = "clean up the trash every day";
    Timer = {
      OnCalendar = "daily";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };
}
