from fcntl import flock, LOCK_EX
from pathlib import Path
import sys
from tempfile import NamedTemporaryFile


OFFICE_HEADER = "OOoUserDict1\nlang: <none>\ntype: positive\n---\n"


def read_text(path):
    try:
        return path.read_text(encoding="utf-8")
    except FileNotFoundError:
        return ""


def words(text):
    return set(filter(str.strip, text.splitlines()))


def aspell_words(path):
    return words(read_text(path).partition("\n")[2])


def office_entries(path):
    header, separator, body = (read_text(path) or OFFICE_HEADER).partition("---\n")
    if header.startswith("OOoUserDict1\n") and "type: positive\n" in header and separator:
        return header + separator, words(body)
    return "", set()


def write_words(path, header, entries):
    content = header + "".join(word + "\n" for word in sorted(entries))
    if read_text(path) == content:
        return
    path.parent.mkdir(parents=True, exist_ok=True)
    with NamedTemporaryFile(dir=path.parent, delete_on_close=False) as temporary:
        temporary.write(content.encode("utf-8"))
        temporary.close()
        Path(temporary.name).replace(path)


def merge(repo, personal, office, *migration_sources):
    personal.parent.mkdir(parents=True, exist_ok=True)
    with personal.with_suffix(".lock").open("a") as lock:
        flock(lock, LOCK_EX)
        header, entries = office_entries(office)
        office_words = {entry.split("==", 1)[0] for entry in entries}
        combined = aspell_words(repo) | words(read_text(personal)) | office_words
        for source in migration_sources:
            combined |= aspell_words(source)

        if repo.is_file():
            write_words(repo, f"personal_ws-1.1 en {len(combined)}\n", combined)
        if migration_sources:
            write_words(personal, "", combined)
            if header and not (office.parents[2] / ".lock").exists():
                write_words(office, header, entries | (combined - office_words))


if __name__ == "__main__":
    merge(*map(Path, sys.argv[1:]))
