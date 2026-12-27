# Research and working guidance

Researched on 2026-11-01. The authoring rules below combine practitioner guidance with learning research; they are not all separately validated experimental findings.

## Starting point

[Michael Nielsen, Augmenting Long-term Memory](https://augmentingcognition.com/ltm.html), 2018, treats card writing as a skill developed through use. Select material connected to meaningful work, retrieve actively, and refine prompts as understanding improves. Break unreliable questions into focused components while retaining useful integrative questions. Atomicity depends on the learner's existing conceptual chunks; it does not restrict cards to elementary facts. He makes a card when a fact seems worth ten minutes of his future time, and usually takes 5 to 20 from a paper, since fewer than 5 leave it isolated from everything else he knows. Those numbers are his habit, not a limit for this skill. For one idea he tries to write at least two questions, preferably three or more. Use linked questions to retain explanations and relationships, then return to the original activity to apply them.

## Prompt design

[Andy Matuschak, How to write good prompts](https://andymatuschak.org/prompts/), 2020, recommends focused, precise, consistent, tractable, effortful retrieval. Ask about mechanisms and applications as well as definitions. The cue should identify the target without making the answer obvious. Use concrete situations to practice recognizing when knowledge applies. Open creative exercises have a less established relationship to ordinary retrieval practice; do not grade them as though they have a single fixed answer.

[Piotr Wozniak, Twenty rules of formulating knowledge](https://www.supermemo.com/en/blog/twenty-rules-of-formulating-knowledge) emphasizes understanding before memorizing, small retrieval targets, simpler wording, sources, and repairing interference. Clozes, images, personal associations, and mnemonics can help. Avoid large unordered sets. Deliberate questions about different aspects of one concept can be useful; accidental duplication adds review work.

## One idea per card

Added on 2026-12-26 from the same three sources, after a deck came out with several claims on most cards.

Wozniak gives two reasons for small cards: simple material is recalled the same way each time, and a card with several parts must be repeated as often as its hardest part needs, while separate cards each get their own interval. His example replaces "What are the characteristics of the Dead Sea?", which has a six sentence answer, with nine questions such as "Where is the Dead Sea located?" and "Why can the Dead Sea keep swimmers afloat?" Redundancy between small cards does not break the rule.

Nielsen kept failing "How to create a soft link from linkname to filename?" He split it into the command, `ln -s`, and the order of the two names, and then routinely got both right. With the combined question he could not tell where his mistake was. That is the reason for the half right test.

Matuschak warns that a question or answer with too much detail leads to incomplete retrieval, and suggests one detail at a time. His "What do you need to make chicken stock?" becomes questions such as "How do bones produce a chicken stock's rich texture?", answered by "They're full of gelatin." He puts optional associations in parentheses in the answer, so that it is clear what has to be recalled. He also advises writing more prompts than feels natural, since an easy one takes only 10 to 30 seconds over its whole first year.

## Empirical support and its limits

[Roediger and Karpicke, Test-enhanced learning](https://pubmed.ncbi.nlm.nih.gov/16507066/), 2006, found that retrieval practice improved delayed retention of prose compared with additional study, despite the advantage of study on an immediate test. This supports asking the learner to retrieve before revealing feedback. It does not establish a universal card format or prove that memorizing isolated answers produces broad transfer.

[Cepeda and colleagues, Distributed practice in verbal recall tasks](https://pubmed.ncbi.nlm.nih.gov/16719566/), 2006, synthesized evidence for distributed practice. Effective spacing depends on the eventual retention interval. This supports reviews distributed over time, rather than a universal sequence of fixed intervals for every learner and subject.

## Anki and review habits

[Anki basics](https://docs.ankiweb.net/manual/getting-started) distinguishes notes, generated cards, note types, and decks. Note types belong to the collection and can serve many decks; a deck organizes cards rather than defining their schema. [Adding and editing](https://docs.ankiweb.net/manual/editing) documents cloze behavior and field based duplicate checking. Sources and explanations belong on the answer side when revealing them would cue recall.

[Deck options](https://docs.ankiweb.net/manual/deck-options) documents FSRS, retention, workload, sibling burying, and leeches. Follow the learner's existing scheduler and client compatibility. If scheduling advice is requested, consult the current manual: higher desired retention increases work, and optimized parameters depend on review history. Forgotten answers should receive Again; Hard is a successful but difficult recall. Do not embed speculative scheduler tuning into exported decks.

Our practical application: review consistently, attempt an answer before revealing it, and grade against the intended target. Address due work before increasing new material. Reduce new cards when the workload becomes unsustainable. Repair, relearn, suspend, or remove repeatedly failing prompts instead of repeatedly forcing them. Bury siblings when appropriate to reduce immediate cueing. Pair SRS with reading, problem solving, conversation, and projects so retrieval supports use.

[Packaged decks](https://docs.ankiweb.net/manual/importing/packaged-decks) explains that `.apkg` can contain notes, cards, note types, media, and learning progress. Import settings and schema changes affect updates; retain stable note identity and compatible note types. Validate with Anki's own importer. Implementation references: [collection API](https://github.com/ankitects/anki/blob/main/pylib/anki/collection.py), [model API](https://github.com/ankitects/anki/blob/main/pylib/anki/models.py), and [package options](https://github.com/ankitects/anki/blob/main/proto/anki/import_export.proto).

The [Anki importer](https://github.com/ankitects/anki/blob/main/rslib/src/import_export/package/apkg/import/notes.rs) compares integer second modification timestamps. Even its always update mode skips notes with equal timestamps. This matters when rebuilding packages rapidly during validation.
