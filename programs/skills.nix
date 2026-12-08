{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  # the helper finds its registry relative to itself, so it runs from inside the skill
  # and is pinned to the same anki build as the installed app
  anki_cards = pkgs.runCommand "anki-cards-skill" { nativeBuildInputs = [ pkgs.makeWrapper ]; } ''
    cp -r ${./skills/anki-cards} $out
    chmod -R u+w $out
    makeWrapper ${pkgs.python3.withPackages (ps: [ ps.pyyaml ])}/bin/python3 $out/bin/package_deck \
      --prefix PYTHONPATH : ${pkgs.anki.lib}/${pkgs.python3.sitePackages} \
      --add-flags $out/scripts/package_deck.py
    substituteInPlace $out/SKILL.md \
      --replace-fail @package_deck@ $out/bin/package_deck \
      --replace-fail @repo_skill@ /etc/nixos/programs/skills/anki-cards \
      --replace-fail @anki_collection@ "${config.home.homeDirectory}/.local/share/Anki2/User 1/collection.anki2"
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
