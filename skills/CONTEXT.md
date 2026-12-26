# skills, agent skills for claude and codex

One job: one skill set linked into both `~/.claude/skills/<name>` and `~/.codex/skills/<name>` as read only store paths.

- `default.nix` holds the `skills` attrset; add a skill by adding an entry. home manager's `programs.claude-code.skills` is not used because it would also take over the claude package and settings.
- `icm-architect` comes from the non flake `icm-architect` input; update it with `nix flake update icm-architect`.
- `anki-cards/` is local. its derivation wraps `scripts/package_deck.py` as `bin/package_deck` with python and anki on the path, and substitutes its path into `SKILL.md`. it reads the note types from the live anki collection on every run, so nothing about them is stored here.

## check

Evaluate a host, then after activation `ls ~/.claude/skills ~/.codex/skills`.
