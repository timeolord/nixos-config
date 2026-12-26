{
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # the helper runs on the same anki build as the installed app and reads the note types from its collection
  anki_cards = pkgs.runCommand "anki-cards-skill" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
    cp -r ${./anki-cards} $out
    chmod -R u+w $out
    makeWrapper ${pkgs.python3}/bin/python3 $out/bin/package_deck \
      --prefix PYTHONPATH : ${pkgs.anki.lib}/${pkgs.python3.sitePackages} \
      --add-flags $out/scripts/package_deck.py
    substituteInPlace $out/SKILL.md \
      --replace-fail @package_deck@ $out/bin/package_deck
  '';
  # one skill set shared by every agent, add new skills here
  skills = {
    icm-architect = inputs.icm-architect;
    anki-cards = anki_cards;
  };
  skill_dirs = [
    ".claude/skills"
    ".codex/skills"
  ];
in
{
  home.file = lib.listToAttrs (
    lib.concatMap (
      dir: lib.mapAttrsToList (name: source: lib.nameValuePair "${dir}/${name}" { inherit source; }) skills
    ) skill_dirs
  );
}
