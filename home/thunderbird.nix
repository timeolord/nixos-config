{ config, lib, ... }:
let
  # thunderbird made this name up on its first start. every host uses it, so the account
  # settings below land in the profile that really gets opened
  profile_folder = "23k74jh9.default";
in
{
  # programs.thunderbird.profiles stays unset: it writes to ~/.thunderbird, and thunderbird
  # would then open that instead of ~/.config/thunderbird
  programs.thunderbird = {
    enable = true;
    policies.Preferences = lib.mapAttrs (_preference_name: value: { Value = value; Status = "locked"; }) {
      # only the inbox is checked otherwise, so sent mail never gets downloaded
      "mail.server.default.check_all_folders_for_new" = true;
      # show every folder on the server, not just the subscribed ones. microsoft's sent items
      # folder stays hidden otherwise
      "mail.server.default.using_subscription" = false;
    };
  };

  xdg.configFile."thunderbird/profiles.ini".text = lib.generators.toINI { } {
    General = {
      StartWithLastProfile = 1;
      Version = 2;
    };
    Profile0 = {
      Name = "default";
      IsRelative = 1;
      Path = profile_folder;
      Default = 1;
    };
  };

  # these settings hold the work address and this repo is public, so the whole file lives
  # encrypted in the repo. the microsoft login is not in it, sign in once on each host
  sops.secrets."thunderbird-account.js" = {
    format = "binary";
    sopsFile = ../secrets/thunderbird-account.js;
    path = "${config.xdg.configHome}/thunderbird/${profile_folder}/user.js";
  };
}
