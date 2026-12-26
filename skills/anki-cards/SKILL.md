---
name: anki-cards
description: Create Anki cards from source material and deliver validated, importable apkg decks using the user's existing shared note types. Use for authoring or revising decks, converting notes into recall prompts, and exporting Anki packages.
---

# Anki cards

Deliver an actual `.apkg`, its editable JSON input, and a brief note and card count. Reuse collection wide note types across decks. Read [research.md](references/research.md) for the evidence and prompt design guidance, and [note_types.md](references/note_types.md) before selecting a model.

## Authoring

1. Read the source and establish what the learner needs to retrieve in practice. Select useful knowledge rather than turning every sentence into a card. Explain unfamiliar prerequisites before drilling them. Do useful work with the available context; ask only when a missing goal or source changes the result.
2. Write one focused retrieval task per card, with a clear answer criterion. Include enough subject, conditions, units, and version context to make it meaningful when mixed with unrelated decks months later. Keep the required answer short; put explanation and source attribution after it on the back.
3. Include causes, distinctions, examples, boundary conditions, and small applications where useful. Build difficult integrations on simpler prompts. Keep long derivations, essays, and open practice exercises separate from ordinary recall cards.
4. Prefer direct questions with `Basic With Source`, or `Basic` when there is no source to give. Use `Cloze` for genuinely useful completion tasks, retaining enough context to identify the missing concept. Use different cloze numbers for separate retrieval tasks; the same number hides multiple spans together. Check every generated sibling for answer leakage. Reverse only when both directions have independent value and unique answers.
5. Resolve ambiguity, trivia, accidental hints, overlapping prompts, and interference between similar concepts. Avoid broad lists; split independent members or ask for a specific relationship. Use diagrams and audio when they test the intended skill. Do not invent source claims, media, quotations, or certainty.
6. Record a source URL or document locator for each note. `Basic With Source` has a `Source` field for this: put one bare address in it, without HTML, because the template makes the link and the style formats it. Give the one source that supports the whole answer. For `Cloze`, append a small source link to `Back Extra`; for specialized models use their appropriate field. For reversed models, either side may become a question; retain provenance in an optional `source` property in the editable JSON when adding it to a field would cue or clutter recall. Do not add fields to an existing shared model to accommodate one deck.

## Shared note types

Use [models.json](references/models.json), a schema snapshot from the user's `User 1` profile. Preserve the original model ID, name, field order, field IDs, template IDs, templates, CSS, and modification metadata. A matching name alone does not establish model identity. Do not create subject specific copies of `Basic` or `Cloze`.

If the live schema may have changed, refresh the registry before building, using the snapshot command below. It copies the database and WAL into a temporary directory, checks that they stayed unchanged during copying, and inspects only the copy. Never open the live collection with Anki's writable backend. If copying detects changes, wait for sync or edits to finish and retry; do not bypass the check. If multiple profiles exist, identify the intended profile before refreshing. Specialized templates may require static media or add-ons; inspect those dependencies before choosing them.

If an existing model cannot express the requested exercise, explain the need for a reusable model. Persist its schema and ID in the registry before using it across packages. Changing existing shared fields or templates affects every deck using them and requires an explicit request.

## Build and validate

Dependencies come from the system NixOS flake, which pins the helper to the same Anki build as the installed app. The small Python helper calls Anki's official Rust backend to preserve its model and package semantics. This skill directory is a read only store path managed by `/etc/nixos`; the registry source lives at `@repo_skill@/references/models.json`, so a snapshot writes there and takes effect in this installed copy after the next rebuild. Until then, pass `--registry @repo_skill@/references/models.json` to `build`. These commands work from any directory and from fish:

```fish
@package_deck@ snapshot --collection '@anki_collection@' --output @repo_skill@/references/models.json
@package_deck@ build --input /absolute/path/deck.json --output /absolute/path/deck.apkg
```

Use this input shape, with exact field names from the selected model:

```json
{
  "namespace": "unix_fundamentals",
  "media": {},
  "notes": [
    {
      "key": "symbolic_link_command",
      "deck": "Computing::Unix",
      "model": "Basic With Source",
      "fields": {
        "Front": "On Unix, which command creates a symbolic link named alias pointing to target?",
        "Back": "<code>ln -s target alias</code>",
        "Source": "https://man7.org/linux/man-pages/man1/ln.1.html"
      },
      "tags": ["unix::files"],
      "cards": 1
    }
  ]
}
```

`cards` is the intended number of cards from that note, including reverse cards and distinct cloze numbers. Supply all model fields, even intentionally empty ones. Field strings are HTML: escape literal code, use `<br>` for line breaks, and use Anki MathJax delimiters for mathematics. `media` maps packaged filenames to local paths relative to the JSON file. Use content specific filenames and include static template assets when needed.

Keep `namespace` and each semantic `key` stable across rebuilds and deck moves. The helper derives GUIDs from them, so wording edits retain note identity. Do not derive keys from answer text, deck names, or array position. Reuse a key only for the same learning target. Preserve these inputs for future revisions; reimport can update existing notes and overwrite local edits depending on import options.

Anki compares note modification times in seconds. Build successive revisions in different seconds so changed wording is recognized; do not force timestamps into the future. Existing cards may retain their current deck on import, even when the package assigns a new deck.

The helper builds in an empty temporary collection, includes only selected models, exports fresh cards with media and without scheduling or deck presets, then imports twice into another temporary collection to check content, model compatibility, media, and duplicate prevention. Inspect the emitted HTML preview for wording, formatting, and answer leakage. HTML preview cannot verify JavaScript, audio playback, or mobile behavior; use a disposable Anki profile for those when relevant. An `.apkg` is required even when a text preview is also requested.

Return links to the package, JSON, and preview with note and card counts and any unresolved source issue. Creating a package does not authorize importing it into the user's live collection, syncing, or changing scheduling settings.
