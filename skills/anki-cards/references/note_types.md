# Current note types

Inspected on 2026-11-01 in `/home/melkmobile/.local/share/Anki2/User 1/collection.anki2`. The registry contains schemas and aggregate counts, not note contents. Refresh when the collection changes.

| Name | Model ID | Fields in order | Templates | Notes |
| --- | --- | --- | --- | --- |
| Basic | 1705255636952 | Front, Back | Card 1 | 31 |
| Basic With Source | 1798273188640 | Front, Back, Source | Card 1 | 19 |
| Basic (and reversed card) | 1705255636953 | Front, Back | Card 1, Card 2 | 22 |
| Basic (optional reversed card) | 1705255636954 | Front, Back, Add Reverse | Card 1, Card 2 | 0 |
| Basic (type in the answer) | 1705255636955 | Front, Back | Card 1 | 0 |
| c-est-quoi-un-bon-film listening | 1172142833 | Audio, Text, Context, Sources, Timestamps, Screenshot | listening | 0 |
| Cloze | 1705255636956 | Text, Back Extra | Cloze | 0 |
| LPCG 1.0 | 1750452913998 | Line, Context, Title, Author, Sequence, Prompt | LPCG1 | 0 |
| Refold Sentence Miner: Sentence | 1717627502205 | Word, Word With Pinyin, Definitions 1, Definitions 2, Example Sentence, Sentence Translation, word_audio, sentence_audio, image | Refold Sentence Miner: Word + Sentence Card | 0 |
| subs2srs | 1352568357693 | SequenceMarker, Audio, Word Audio, Snapshot, Video, Expression, Meaning, Reading, Notes, am-study-morphs, am-highlighted, Word | Card 1 | 0 |
| Vocabulary-French | 1750517063106 | Word, Example Sentence, Sentence Reading, Sentence Translation, Meaning, Reading, Grammatical Gender, Language | Used in Sentence, Gender, English to Target Language, Sentence Translation, Reading, Read Sentence, English Word Production, Vocab Alone | 5 |
| 🇫🇷 MvJ | 1783292436035 | Sentence, Sentence Audio, Word, Word Audio, Definition, Definition Audio, am-study-morphs, Image, Notes, Context | 🇫🇷 MvJ | 9076 |

`Basic With Source` was added on 2026-12-26. It is `Basic` plus `Source`, which holds one bare address and shows as a small grey link under the answer, or not at all when empty.

Use `Basic With Source` for general questions, `Basic` when there is no source, and `Cloze` for focused completions. `Basic (and reversed card)` always generates two directions; `Basic (optional reversed card)` uses the `Add Reverse` field to enable the second direction. Use the typing variant only when exact written production is the goal.

`Vocabulary-French` has eight templates, some conditional. Inspect template requirements and use the intended `cards` count to catch excessive siblings. The imported sentence and listening models may have complex JavaScript, static media, or add-on assumptions; they are available when the exercise needs them, rather than mandatory for all language cards. `Refold Sentence Miner: Sentence` contains Pinyin fields, so do not choose it for French based on its name alone.

Keep source and explanatory material in the existing answer fields. Do not rename imported fields or normalize the mixed capitalization in their names. Note counts describe this snapshot, not the number of templates that every new note generates.
