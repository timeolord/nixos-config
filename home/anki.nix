{ config, lib, pkgs, ... }:
let
  openrouter_key = ../secrets/openrouter-api-key;
  sync_username = ../secrets/anki-sync-username;
  sync_key = ../secrets/anki-sync-key;
  has = builtins.pathExists;
  has_sync_login = has sync_username && has sync_key;

  # not in nixpkgs. on startup it copies its settings from the profile folder into the addon folder,
  # which is read only here and pops up a warning, so skip that and take them from withConfig
  ankimorphs = pkgs.anki-utils.buildAnkiAddon {
    pname = "ankimorphs";
    version = "6.4.0";
    src = pkgs.fetchzip {
      url = "https://github.com/mortii/anki-morphs/releases/download/v6.4.0/ankimorphs-v6-4-0.ankiaddon";
      extension = "zip";
      stripRoot = false;
      hash = "sha256-FACSpB/zXBo/4cc0j2m2LHDrI7HUVnzbVbp8+u4wue4=";
    };
    postPatch = ''
      substituteInPlace __init__.py \
        --replace-fail "gui_hooks.profile_did_open.append(load_am_profile_configs)" "pass"
    '';
  };
in
# anki is fully declared here: preferences and addons are read only while it runs, so change them
# in this file. cards, decks and note types live in the collection and come in through sync.
# the login and the api key wait for their secrets so the config still builds before there are any
lib.mkMerge [
  {
    programs.anki = {
      enable = true;
      addons = [
        pkgs.ankiAddons.anki-connect
        ankimorphs
      ];
      profiles."User 1" = {
        default = true;
        sync = {
          autoSync = true;
          syncMedia = true;
        };
      };
    };
  }

  (lib.mkIf has_sync_login {
    sops.secrets = lib.genAttrs [ "anki-sync-username" "anki-sync-key" ] (name: {
      format = "binary";
      sopsFile = ../secrets + "/${name}";
      mode = "0400";
    });
    programs.anki.profiles."User 1".sync = {
      usernameFile = config.sops.secrets.anki-sync-username.path;
      keyFile = config.sops.secrets.anki-sync-key.path;
    };
  })

  # the card pipeline in ~/language-learning reads the key from this file, it never enters the env
  (lib.mkIf (has openrouter_key) {
    sops.secrets.openrouter-api-key = {
      format = "binary";
      sopsFile = openrouter_key;
      mode = "0400";
    };
    home.sessionVariables.OPENROUTER_API_KEY_FILE = config.sops.secrets.openrouter-api-key.path;
  })
]
