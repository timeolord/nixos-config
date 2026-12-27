import argparse
import base64
import copy
import hashlib
import html
import json
import mimetypes
import re
import shutil
import tempfile
from contextlib import contextmanager
from pathlib import Path

from anki.collection import Collection, ExportAnkiPackageOptions, ImportAnkiPackageOptions, ImportAnkiPackageRequest


def require(condition, message):
    if not condition:
        raise ValueError(message)


def find_only_collection():
    found = list(Path.home().glob(".local/share/Anki2/*/collection.anki2"))
    require(len(found) == 1, f"expected one anki profile, found {[str(p) for p in found]}; choose one with --collection")
    return found[0]


@contextmanager
def open_collection_copy(collection_path):
    require(collection_path.is_file(), f"missing collection: {collection_path}")
    with tempfile.TemporaryDirectory(prefix="anki-copy-") as directory:
        paths = [collection_path, Path(str(collection_path) + "-wal")]
        state = lambda: [(p.exists(), p.stat().st_size, p.stat().st_mtime_ns) if p.exists() else (False, 0, 0) for p in paths]
        before = state()
        copied_path = Path(directory) / "collection.anki2"
        for path in paths:
            if path.exists():
                shutil.copy2(path, str(copied_path) + str(path)[len(str(collection_path)):])
        require(state() == before, "collection changed during copying; wait for edits and sync to finish, then retry")
        collection = Collection(str(copied_path))
        try:
            require(collection.db.scalar("pragma integrity_check") == "ok", "copied collection failed integrity check")
            yield collection
        finally:
            collection.close()


def list_models(collection_path):
    with open_collection_copy(collection_path) as collection:
        for model in collection.models.all():
            print(json.dumps({"model": model["name"], "fields": [f["name"] for f in model["flds"]],
                              "templates": [t["name"] for t in model["tmpls"]], "notes": collection.models.use_count(model)}, ensure_ascii=False))


def install_models(collection, models):
    original_models = list(collection.models.all_names_and_ids())
    sentinel = copy.deepcopy(models[0])
    sentinel.update(id=9000000000000, name="_anki_build_sentinel")
    collection._backend.add_or_update_notetype(
        json=json.dumps(sentinel).encode(), preserve_usn_and_mtime=True, skip_checks=False)
    for model in original_models:
        collection.models.remove(model.id)
    for model in models:
        result = collection._backend.add_or_update_notetype(
            json=json.dumps(model).encode(), preserve_usn_and_mtime=True, skip_checks=False)
        require(result == model["id"], f"model identity changed: {model['name']}")
        require(collection.models.get(result)["name"] == model["name"], "model name changed")
    collection.models.remove(sentinel["id"])


def note_guid(namespace, key):
    return hashlib.sha256(json.dumps([namespace, key], ensure_ascii=False).encode()).hexdigest()[:20]


def read_required_answer(note):
    before_small_text = re.split(r"<small\b", note["fields"].get("Back", ""), maxsplit=1)[0]
    return " ".join(html.unescape(re.sub(r"<[^>]+>", " ", before_small_text)).split())


def find_compound_answers(notes):
    """
    >>> note = lambda key, back: {"key": key, "fields": {"Back": back}}
    >>> find_compound_answers([
    ...     note("one_claim", "Any aim at all.<br><br><small>Like a branch. To someone drowning.</small>"),
    ...     note("two_sentences", "It runs out. Then we fall back on fear."),
    ...     note("extra_paragraph", "Balance.<br><br>But it is imaginary."),
    ...     note("fifteen_words", "word " * 15), note("sixteen_words", "word " * 16),
    ...     {"key": "cloze", "fields": {"Text": "{{c1::word}}"}}])
    ['two_sentences', 'extra_paragraph', 'sixteen_words']
    """
    # only a hint: a short answer can still hold two ideas, and an abbreviation can look like the end of a sentence
    return [note["key"] for note in notes for required_answer in [read_required_answer(note)]
            if len(required_answer.split()) > 15 or re.search(r"[.?!][\"')”’]*\s+\S", required_answer)]


def preview_frame(collection, content):
    def inline_asset(match):
        path = Path(collection.media.dir()) / html.unescape(match[2])
        if not path.is_file() or path.parent != Path(collection.media.dir()):
            return match[0]
        mime = mimetypes.guess_type(path.name)[0] or "application/octet-stream"
        return f"src={match[1]}data:{mime};base64,{base64.b64encode(path.read_bytes()).decode()}{match[1]}"
    content = re.sub(r'''src=(["'])([^"']+)\1''', inline_asset, content)
    return f"<iframe sandbox='allow-scripts' style='width:100%;height:16rem;border:0' srcdoc='{html.escape(content, quote=True)}'></iframe>"


def verify_package(package_path, models, expected, directory):
    collection = Collection(str(directory / "verify.anki2"))
    try:
        install_models(collection, models)
        for iteration in range(2):
            collection.import_anki_package(ImportAnkiPackageRequest(
                package_path=str(package_path), options=ImportAnkiPackageOptions(
                    merge_notetypes=False, update_notes=0, update_notetypes=1,
                    with_scheduling=False, with_deck_configs=False)))
            require(collection.note_count() == len(expected), f"note count mismatch after import {iteration + 1}")
            require(collection.card_count() == sum(n["cards"] for n in expected.values()), "card count mismatch")
        actual_models = {m["id"]: m for m in collection.models.all()}
        require(set(actual_models) == {m["id"] for m in models}, "import duplicated or replaced shared models")
        for model in models:
            actual = actual_models[model["id"]]
            for key in ("name", "flds", "tmpls", "css", "type"):
                require(actual[key] == model[key], f"model schema mismatch: {model['name']} {key}")
        sections = []
        for note_id in collection.find_notes(""):
            note = collection.get_note(note_id)
            target = expected.get(note.guid)
            require(target is not None, "unexpected note identity")
            require(note.mid == target["model_id"] and dict(note.items()) == target["fields"], "note content mismatch")
            require(set(note.tags) == set(target["tags"]), "note tag mismatch")
            cards = note.cards()
            require(len(cards) == target["cards"], "note generated unexpected cards")
            for card in cards:
                require(card.type == 0 and card.queue == 0 and card.reps == 0, "package contains learning progress")
                require(collection.decks.name(card.did) == target["deck"], "card landed in an unexpected deck")
                sections.append(f"<section><h2>{html.escape(target['key'])}</h2>{preview_frame(collection, card.question())}"
                                f"<details><summary>answer</summary>{preview_frame(collection, card.answer())}</details></section>")
        require(not collection.get_empty_cards().notes, "package contains empty cards")
        media = collection.media.check()
        require(not media.missing, f"missing media: {list(media.missing)}")
        return "<!doctype html><meta charset='utf-8'><title>card preview</title><style>body{max-width:60rem;margin:2rem auto}section{border-bottom:1px solid #888;padding:1rem}details{margin-top:1rem}</style>" + "\n".join(sections)
    finally:
        collection.close()


def build(input_path, output_path, collection_path):
    require(output_path.suffix == ".apkg", "output must end in .apkg")
    data = json.loads(input_path.read_text())
    require(isinstance(data.get("namespace"), str) and data["namespace"].strip(), "namespace is required")
    require(isinstance(data.get("notes"), list) and data["notes"], "notes must be a nonempty list")
    with open_collection_copy(collection_path) as collection:
        live_models = {m["name"]: m for m in collection.models.all()}
    names = {n["model"] for n in data["notes"]}
    require(names <= live_models.keys(), f"unknown models: {names - live_models.keys()}")
    models = [live_models[name] for name in sorted(names)]
    expected = {}
    for note in data["notes"]:
        require(isinstance(note.get("key"), str) and note["key"].strip(), "each note needs a stable key")
        require(isinstance(note.get("deck"), str) and note["deck"].strip(), "each note needs a deck")
        require(type(note.get("cards")) is int and note["cards"] > 0, "each note needs an intended card count")
        fields = [f["name"] for f in live_models[note["model"]]["flds"]]
        require(set(note["fields"]) == set(fields), f"wrong fields for {note['key']}: expected {fields}")
        require(all(isinstance(v, str) for v in note["fields"].values()), "field values must be HTML strings")
        require(note["fields"][fields[0]].strip(), "first field cannot be empty")
        require(all(isinstance(t, str) and t and not any(c.isspace() for c in t) for t in note["tags"]), "tags must be nonempty strings without whitespace")
        guid = note_guid(data["namespace"], note["key"])
        require(guid not in expected, f"duplicate note key: {note['key']}")
        expected[guid] = dict(note, model_id=live_models[note["model"]]["id"])
    with tempfile.TemporaryDirectory(prefix="anki-build-") as directory:
        directory = Path(directory)
        package_path = directory / "deck.apkg"
        collection = Collection(str(directory / "build.anki2"))
        try:
            install_models(collection, models)
            for name, relative_path in data.get("media", {}).items():
                require(Path(name).name == name and name not in (".", ".."), "media names must be plain filenames")
                source = input_path.parent / relative_path
                actual_name = collection.media.write_data(name, source.read_bytes())
                require(actual_name == name, f"Anki renamed media: {name} to {actual_name}")
            for guid, spec in expected.items():
                note = collection.new_note(collection.models.get(spec["model_id"]))
                note.guid = guid
                note.tags = spec["tags"]
                for name, value in spec["fields"].items():
                    note[name] = value
                collection.add_note(note, collection.decks.id(spec["deck"]))
                require(len(note.card_ids()) == spec["cards"], f"unexpected card count: {spec['key']}")
            collection.export_anki_package(out_path=str(package_path), options=ExportAnkiPackageOptions(
                with_scheduling=False, with_deck_configs=False, with_media=True, legacy=False), limit=None)
        finally:
            collection.close()
        preview = verify_package(package_path, models, expected, directory)
        output_path.parent.mkdir(parents=True, exist_ok=True)
        shutil.copy2(package_path, output_path)
        output_path.with_suffix(".html").write_text(preview)
        print(json.dumps({"notes": len(expected), "cards": sum(n["cards"] for n in expected.values()),
                          "models": sorted(names), "output": str(output_path), "verified_imports": 2,
                          "compound_answers": find_compound_answers(data["notes"])}, ensure_ascii=False))


def main():
    parser = argparse.ArgumentParser()
    commands = parser.add_subparsers(dest="command", required=True)
    listing = commands.add_parser("list_models")
    export = commands.add_parser("build")
    export.add_argument("--input", type=Path, required=True)
    export.add_argument("--output", type=Path, required=True)
    for command in (listing, export):
        command.add_argument("--collection", type=Path)
    args = parser.parse_args()
    collection_path = (args.collection or find_only_collection()).resolve()
    if args.command == "list_models":
        list_models(collection_path)
    else:
        build(args.input.resolve(), args.output.resolve(), collection_path)


if __name__ == "__main__":
    main()
