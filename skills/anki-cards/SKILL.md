---
name: anki-cards
description: Create Anki cards from source material and deliver validated, importable apkg decks using the user's existing shared note types. Use for authoring or revising decks, converting notes into recall prompts, and exporting Anki packages.
---

# Anki cards

Deliver an actual `.apkg`, its editable JSON input, and a brief note and card count. Reuse collection wide note types across decks. Read [research.md](references/research.md) for the evidence and prompt design guidance.

## Choosing what to learn

The aim is the gist: being able to say what a topic is, why it matters and how it works, and to talk about it. Go deeper only when the user asks to know the subject well.

1. Make a card only for something worth about ten minutes of the user's future time, which is roughly what a card costs over its life.
2. Rank what is left. Core comes first: what it is, why it matters, how it works. Then links to things the user already knows. Then details, such as names, dates, numbers and anecdotes, each only with a reason, like being surprising or good in conversation.
3. Make 8 to 15 cards for an article, at most 20 for a dense one, and fewer for a short one. Exceed this only when the user asks for more. Never add cards to reach a number.
4. When there are more than 10 cards, show the ranked list of questions with short answers and what was left out, and wait for approval before building. Otherwise build, and list what was left out in the reply, so the user can ask for any of it back.
5. Keep the notes in the JSON in ranked order. Anki introduces new cards in that order, so stopping early still leaves the core. When a card needs another one first, put the simpler one ahead of it.

## Authoring

1. Explain unfamiliar prerequisites before drilling them. Do useful work with the available context; ask only when a missing goal or source changes the result.
2. Write one focused retrieval task per card, with a clear answer criterion. Include enough subject, conditions, units, and version context to make it meaningful when mixed with unrelated decks months later. Keep the required answer short; put explanation and source attribution after it on the back.
3. Include causes, distinctions, examples, boundary conditions, and small applications where useful. Build difficult integrations on simpler prompts. Keep long derivations, essays, and open practice exercises separate from ordinary recall cards.
4. Prefer direct questions with `Basic With Source`, or `Basic` when there is no source to give. Use `Cloze` for genuinely useful completion tasks, retaining enough context to identify the missing concept. Use different cloze numbers for separate retrieval tasks; the same number hides multiple spans together. Check every generated sibling for answer leakage. Reverse only when both directions have independent value and unique answers.
5. Resolve ambiguity, accidental hints, overlapping prompts, and interference between similar concepts. Avoid broad lists; split independent members or ask for a specific relationship. Use diagrams and audio when they test the intended skill. Do not invent source claims, media, quotations, or certainty.
6. Record a source URL or document locator for each note. `Basic With Source` has a `Source` field for this: put one bare address in it, without HTML, because the template makes the link and the style formats it. Give the one source that supports the whole answer. For `Cloze`, append a small source link to `Back Extra`; for specialized models use their appropriate field. For reversed models, either side may become a question; retain provenance in an optional `source` property in the editable JSON when adding it to a field would cue or clutter recall. Do not add fields to an existing shared model to accommodate one deck.
7. Give each topic or article its own subdeck of Trivia, named `All::Trivia::<Topic>`, such as `All::Trivia::Public Universal Friend`, unless the user names another deck. Everything the user studies sits under `All`.

## Shared note types

Anki calls these note types; the JSON and the helper call them models. The helper reads them from the user's collection on every run, so there is no stored copy to refresh. Run `list_models` to see the current names, fields in order, card templates and how many notes use each one.

Use `Basic With Source` for general questions, `Basic` when there is no source, and `Cloze` for focused completions. `Basic (and reversed card)` always makes both directions; `Basic (optional reversed card)` makes the second one when `Add Reverse` is filled in. Use the typing variant only when exact written production is the goal. The other models belong to particular decks or to the card pipeline in `~/language-learning`, and may rely on scripts, media or add-ons, so use them only when the user asks.

Do not make subject specific copies of `Basic` or `Cloze`. If no model can express the exercise, explain what a new reusable one would need and let the user decide. Changing the fields or templates of an existing model affects every deck using it and requires an explicit request.

The helper copies the collection to a temporary directory and opens only the copy. Never open the live collection with Anki's writable backend. If it reports that the collection changed during copying, wait for edits or sync to finish and retry.

## Build and validate

The helper runs on the same Anki build as the installed app and uses its official backend. These commands work from any directory and from fish:

```fish
@package_deck@ list_models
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
      "deck": "All::Trivia::Unix Fundamentals",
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
