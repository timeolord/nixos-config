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

  # lets the card pipeline ask ankimorphs to sort again, it can only do that from its own menu otherwise
  recalc-through-ankiconnect = pkgs.anki-utils.buildAnkiAddon {
    pname = "recalc-through-ankiconnect";
    version = "1.0";
    src = pkgs.writeTextDir "__init__.py" ''
      import sys
      from aqt import gui_hooks, mw

      def add_recalc_actions() -> None:
          connect = sys.modules["anki-connect"]

          @connect.util.api()
          def recalcAnkiMorphs(self):
              sys.modules["ankimorphs"].recalc.recalc_main.recalc()

          @connect.util.api()
          def isAnkiBusy(self):
              return bool(mw.progress.busy())

          connect.AnkiConnect.recalcAnkiMorphs = recalcAnkiMorphs
          connect.AnkiConnect.isAnkiBusy = isAnkiBusy

      gui_hooks.profile_did_open.append(add_recalc_actions)
    '';
  };

  # a card with a video aborts anki when the clip gets decoded on an nvidia card through va-api, so decode
  # on the cpu instead. the flag has to be there before anki starts, hence a wrapper around the wrapper
  anki-with-cpu-video = pkgs.anki // {
    withAddons = addons: pkgs.symlinkJoin {
      name = "anki-with-cpu-video-${pkgs.anki.version}";
      paths = [ (pkgs.anki.withAddons addons) ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = ''
        wrapProgram $out/bin/anki --set QTWEBENGINE_CHROMIUM_FLAGS --disable-accelerated-video-decode
      '';
    };
  };

  card_languages = [ "french" "mandarin" ];

  # one filter per language, told apart by the tag every note gets. the words are already split into
  # base forms by ~/language-learning, so ankimorphs only has to cut at the spaces
  ankimorphs_filter = language: {
    note_type = "Heard Word";
    field = "Sentence Words";
    tags = {
      include = [ language ];
      exclude = [ ];
    };
    morphemizer_description = "AnkiMorphs: Simple Space Splitter";
    morph_priority_selection = "${language}_film_priority.csv";
    read = true;
    modify = true;
    # fills am-study-morphs with the new word, the review reads it from there
    extra_study_morphs = true;
    extra_all_morphs = false;
    extra_all_morphs_count = false;
    extra_highlighted = false;
    extra_score = false;
    extra_score_terms = false;
    extra_unknown_morphs = false;
    extra_unknown_morphs_count = false;
  };

  # links straight into the repo, so new words count without a rebuild
  word_list_links = lib.listToAttrs (map (file: {
    name = "${config.xdg.dataHome}/Anki2/User 1/${file}";
    value.source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/language-learning/_shared/ankimorphs/${file}";
  }) ([
    "known-morphs/everyday_mandarin_words.csv"
    "known-morphs/studied_french_words.csv"
  ] ++ map (language: "priority-files/${language}_film_priority.csv") card_languages));
in
# anki is fully declared here: preferences and addons are read only while it runs, so change them
# in this file. cards, decks and note types live in the collection and come in through sync.
# the login and the api key wait for their secrets so the config still builds before there are any
lib.mkMerge [
  {
    home.file = word_list_links;

    programs.anki = {
      enable = true;
      package = anki-with-cpu-video;
      addons = [
        pkgs.ankiAddons.anki-connect
        recalc-through-ankiconnect
        (ankimorphs.withConfig {
          config = {
            filters = map ankimorphs_filter card_languages;
            read_known_morphs_folder = true;
            # every card in the study decks was approved by hand, so never skip one while reviewing
            skip_no_unknown_morphs = false;
            skip_unknown_morph_seen_today_cards = false;
            skip_when_contains_fresh_morphs = false;
          };
        })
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
