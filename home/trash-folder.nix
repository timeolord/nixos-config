{ pkgs, ... }:
# trash-put moves files to ~/.local/share/Trash, or to /.trash when they are on another volume than home.
# the shared prompt in claude.nix tells agents to use it instead of rm
let
  trash_cli_with_one_shared_folder = pkgs.trash-cli.overrideAttrs (old: {
    postPatch = old.postPatch + ''
      # upstream only knows the shared folder as .Trash
      substituteInPlace trashcli/lib/trash_dirs.py \
        --replace-fail "'.Trash/%s'" "'.trash/%s'" \
        --replace-fail "(volume, '.Trash')" "(volume, '.trash')"
      substituteInPlace trashcli/trash_dirs_scanner.py --replace-fail "(volume, '.Trash'," "(volume, '.trash',"

      # files on other drives are copied to /.trash instead of a .Trash-1000 on the drive itself
      substituteInPlace trashcli/put/trash_directories_finder.py \
        --replace-fail "in volume_trash_dir2(volume, uid):" "in (volume_trash_dir1('/', uid) if volume != '/' else ()):"
      substituteInPlace trashcli/put/janitor_tools/trash_dir_checker.py \
        --replace-fail "if not same_volume:" "if not same_volume and not candidate.trash_dir_path.startswith('/.trash/'):"

      # upstream drops the copy when deleting the original fails halfway, which loses whatever was already deleted
      substituteInPlace trashcli/put/janitor_tools/put_trash_dir.py \
        --replace-fail "self.fs.remove_file(paths.backup_copy_path)" "return Left(UnableToMoveFileToTrash(error))"
    '';
  });
in
{
  home.packages = [ trash_cli_with_one_shared_folder ];

  systemd.user.services.trash-folder-cleanup = {
    Unit.Description = "delete files that have been in the trash for over seven days";
    Service = {
      Type = "oneshot";
      ExecStart = "${trash_cli_with_one_shared_folder}/bin/trash-empty -f 7";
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
