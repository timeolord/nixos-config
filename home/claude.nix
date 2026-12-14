{
  config,
  inputs,
  lib,
  pkgs,
  userName,
  ...
}:
let
  prompt = ''
    I use NixOS, so for all dependencies make sure there is a flake.nix, along with a .envrc with "use flake". All comments should be lowercase written informally, without the use of any dashes. I prefer concise one liners and functional programming patterns. I prefer to use the languages Rust, Zig, and Haskell. I want functions to be named in snakecase. I use fish instead of bash. In Zig I do not want any default values to be used. If a default value is needed, a constructor should be used instead. Please avoid AI mannerisms, like em dashes, emojis, and unnecessary bolding, just use headers and text, with code snippets if necessary.

    Whenever starting a new project, use the icm-architect skill and follow ICM (Interpretable Context Methodology) principles to lay out the workspace: a small routing AGENTS.md at the root, one folder per job, numbered folders where order matters, a CONTEXT.md contract in every working folder, reference material kept apart from outputs, and a check at the end of every step.

    Use atomic commits, one per logical change, each with a single lowercase sentence that minimally describes the change. Never add any Claude or AI attribution to commits or pull requests, including Co-Authored-By trailers or "generated with" notes.
  '';
in
{
  home.file.".claude/CLAUDE.md".text = prompt;
  # forced because claude writes its own copy and an old backup is in the way
  home.file.".claude/settings.json" = {
    force = true;
    text = builtins.toJSON {
      model = "opus";
      tui = "fullscreen";
      theme = "dark";
      idleCompaction = false;
      # empty strings and no session url, so claude suggests no co authored trailer or generated with note
      attribution = {
        commit = "";
        pr = "";
        sessionUrl = false;
      };
    };
  };
  home.file.".codex/AGENTS.md".text = prompt;
  home.activation.codex_defaults = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run ${pkgs.python3.withPackages (ps: [ ps.tomlkit ])}/bin/python3 - <<'PY'
    import os
    from pathlib import Path
    import tomlkit

    path = Path("${config.home.homeDirectory}/.codex/config.toml")
    path.parent.mkdir(parents=True, exist_ok=True)
    original = path.read_text() if path.exists() else ""
    settings = tomlkit.parse(original)
    settings.update(sandbox_mode="workspace-write", approval_policy="on-request", approvals_reviewer="auto_review")
    updated = tomlkit.dumps(settings)
    if updated != original:
        temporary = path.with_suffix(".toml.tmp")
        temporary.touch(mode=0o600, exist_ok=False)
        temporary.write_text(updated)
        os.replace(temporary, path)
    PY
  '';

  home.packages = with pkgs; [
    claude-code
    inputs.codex.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
