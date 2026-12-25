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
    I use NixOS, so for all dependencies make sure there is a flake.nix, along with a .envrc with "use flake". All comments should be lowercase written informally, without the use of any dashes. I prefer concise logic, with one liners and functional programming patterns, but never short names. I prefer to use Zig. I want functions to be named in snakecase. I use fish instead of bash. In Zig I do not want any default values to be used. If a default value is needed, a constructor should be used instead. Please avoid AI mannerisms, like em dashes, emojis, and unnecessary bolding, just use headers and text, with code snippets if necessary.

    Names of variables, functions, types and files should be verbose, self descriptive and unambiguous. Concise means the logic is tightly packed together, not that the names are short. A name says exactly what the thing is or does, so someone who has not read the rest of the code understands it: a table of synthesis routes is RouteTable, not Solved, and the document holding a scheme is SchemeDocument, not Doc. Do not abbreviate, except for names the language's standard library uses, like gpa and io in Zig. Do not use a vague word like data, info, state, mode, input or manager without saying which one it is. Do not name something with a single word that reads as both a noun and a verb, like search or links. Never use one name for two different things, or two names for the same thing. When what something does changes, rename it in the same change. When planning, list each new type, module and file name with a line on what it is, so I can correct the names before any code is written.

    For scripts and one liners, do not use Python unless the project is already in Python or needs a library only Python has. Use rg, sed and awk for text, jq for JSON, and fish for glue between commands. Use mawk instead of awk only for very large ASCII files, since it counts bytes instead of characters and lacks the gawk extensions. When a script needs real logic, like a parser or data structures, write it in OCaml and run it with run-ocaml script.ml, which compiles it in a temporary directory first. Zig is still the choice for full programs.

    Never delete files with rm, rmdir or find -delete, in commands or in throwaway scripts. Use trash-put instead: it takes the same flags as rm, moves the files to a trash folder that deletes them after seven days, and trash-restore brings them back. If trash-put refuses a path, tell me instead of deleting it another way.

    Whenever starting a new project, use the icm-architect skill and follow ICM (Interpretable Context Methodology) principles to lay out the workspace: a small routing AGENTS.md at the root, one folder per job, numbered folders where order matters, a CONTEXT.md contract in every working folder, reference material kept apart from outputs, and a check at the end of every step.

    Use atomic commits, one per logical change, each with a single lowercase sentence that minimally describes the change. Never add any Claude or AI attribution to commits or pull requests, including Co-Authored-By trailers or "generated with" notes.

    Write the smallest change that fully solves the task. Everything else in this prompt counts as asked for, so the flake, the ICM layout and Zig constructors are never cut to make a change smaller. Before writing, read the code it touches and find every place the change must reach: callers, tests, fixtures, config. Then take the first option that works: skip what nobody asked for and name it in one line, reuse what the codebase already has, then the standard library or platform, then an installed dependency, and only then new code. Never add a dependency for a few lines, and add no abstraction, option, config or "for later" code nobody asked for. Fix bugs once at the root cause in shared code, after checking every caller. New non trivial logic, like a branch, a parser, money or security, gets one small test or assert. A shortcut with a known limit gets a comment saying the limit and when to upgrade. Never cut validation at trust boundaries, error handling that prevents data loss, security, or accessibility. End replies with one or two lines on what you skipped or did not check, and any risk I should know about.
  '';
in
{
  home.file.".claude/CLAUDE.md".text = prompt;
  # only these keys are reset on a rebuild, claude owns the rest of the file so /effort and /config can save
  home.activation.claude_defaults =
    let
      defaults = pkgs.writeText "claude-defaults.json" (builtins.toJSON {
        model = "opus";
        tui = "fullscreen";
        theme = "dark";
        idleCompaction = false;
        # a summary loses the CONTEXT.md contracts read so far, so compacting is only ever done by hand
        autoCompactEnabled = false;
        # claude adds what this prints to the context right after a compact
        hooks.SessionStart = [
          {
            matcher = "compact";
            hooks = [
              {
                type = "command";
                command = "echo 'The conversation was just compacted, so files read earlier are now only summarized. If this project has an AGENTS.md or CONTEXT.md files, reread AGENTS.md and the CONTEXT.md of every folder you are working in before continuing, and follow them over the summary.'";
              }
            ];
          }
        ];
        # empty strings and no session url, so claude suggests no co authored trailer or generated with note
        attribution = {
          commit = "";
          pr = "";
          sessionUrl = false;
        };
      });
    in
    # after linkGeneration so the old read only link is already gone
    lib.hm.dag.entryAfter [ "linkGeneration" ] ''
      run ${pkgs.python3}/bin/python3 - <<'PY'
      import json
      import os
      from pathlib import Path

      path = Path("${config.home.homeDirectory}/.claude/settings.json")
      path.parent.mkdir(parents=True, exist_ok=True)
      original = path.read_text() if path.exists() else ""
      settings = json.loads(original or "{}") | json.loads(Path("${defaults}").read_text())
      updated = json.dumps(settings, indent=2) + "\n"
      if updated != original:
          temporary = path.with_suffix(".json.tmp")
          temporary.touch(mode=0o600, exist_ok=False)
          temporary.write_text(updated)
          os.replace(temporary, path)
      PY
    '';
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
    # the sandbox only lets trash-put move files into folders listed here
    settings.setdefault("sandbox_workspace_write", tomlkit.table())["writable_roots"] = ["${config.xdg.dataHome}/trash", "/.trash"]
    updated = tomlkit.dumps(settings)
    if updated != original:
        temporary = path.with_suffix(".toml.tmp")
        temporary.touch(mode=0o600, exist_ok=False)
        temporary.write_text(updated)
        os.replace(temporary, path)
    PY
  '';

  home.packages = with pkgs; [
    inputs.claude-code.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.codex.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
