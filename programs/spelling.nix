{
  config,
  lib,
  pkgs,
  ...
}:
let
  hunspell = pkgs.hunspell.withDicts (
    dicts: with dicts; [
      en_CA
      en-gb-ise
      en_US
    ]
  );
  repo_dict = "/etc/nixos/programs/aspell/en.pws";
  legacy_dict = "${config.home.homeDirectory}/.aspell.en.pws";
  personal_dict = "${config.xdg.dataHome}/hunspell/personal";
  office_profile = "${config.xdg.configHome}/libreoffice/4";
  office_dict = "${office_profile}/user/wordbook/standard.dic";
  merge_command = "${lib.getExe pkgs.python3} ${./merge-personal-words.py}";
  dictionaries = lib.escapeShellArgs [
    repo_dict
    personal_dict
    office_dict
  ];
in
{
  home.packages = [
    hunspell
    (pkgs.libreoffice.override {
      extraMakeWrapperArgs = [
        "--set-default"
        "SAL_USE_VCLPLUGIN"
        "gtk3"
        "--prefix"
        "DICPATH"
        ":"
        "${hunspell}/share/hunspell"
      ];
    })
  ];

  home.sessionVariables.WORDLIST = personal_dict;

  programs.emacs.extraConfig = lib.mkBefore ''
    (setq ispell-program-name "${lib.getExe hunspell}"
          ispell-dictionary "en_CA"
          ispell-personal-dictionary "${personal_dict}")
  '';

  home.activation.spelling = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${merge_command} ${dictionaries} ${
      lib.escapeShellArgs [
        ./aspell/en.pws
        legacy_dict
      ]
    }
  '';

  systemd.user.paths.hunspell-dict-sync = {
    Unit.Description = "watch for personal words added in hunspell or libreoffice";
    Path.PathChanged = [
      personal_dict
      office_dict
    ];
    Install.WantedBy = [ "default.target" ];
  };

  systemd.user.services.hunspell-dict-sync = {
    Unit.Description = "merge new spelling words into the nixos repo";
    Service = {
      Type = "oneshot";
      ExecStart = "${merge_command} ${dictionaries}";
    };
  };
}
