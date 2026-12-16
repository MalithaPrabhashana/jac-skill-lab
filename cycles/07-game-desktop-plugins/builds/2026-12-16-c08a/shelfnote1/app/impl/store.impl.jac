impl open_library(home: str) -> Library {
    lib = Library(home=home);
    lib.load();
    return lib;
}

impl clean_name(name: str, fallback: str) -> str {
    cleaned = " ".join(name.split());
    return cleaned or fallback;
}

impl matches(note: Note, words: list[str]) -> bool {
    hay = (note.title + "\n" + note.text).lower();
    for word in words {
        if word not in hay {
            return False;
        }
    }
    return True;
}

impl shelf_to_data(s: Shelf) -> dict[str, any] {
    return {"id": s.id, "name": s.name};
}

impl note_to_data(n: Note) -> dict[str, any] {
    files: list[dict[str, any]] = [];
    for a in n.attachments {
        files.append({"id": a.id, "name": a.name, "size": a.size, "file": a.file});
    }
    return {
        "id": n.id,
        "shelf": n.shelf,
        "title": n.title,
        "text": n.text,
        "changed": n.changed,
        "attachments": files,
    };
}

impl note_from_data(data: dict[str, any]) -> Note {
    files: list[Attachment] = [];
    for a in data.get("attachments", []) {
        files.append(
            Attachment(
                id=str(a["id"]), name=str(a["name"]), size=int(a["size"]), file=str(a["file"])
            ),
        );
    }
    return Note(
        id=str(data["id"]),
        shelf=str(data["shelf"]),
        title=str(data["title"]),
        text=str(data["text"]),
        changed=float(data["changed"]),
        attachments=files,
    );
}

impl Library.load {
    path = os.path.join(self.home, "library.json");
    if not os.path.exists(path) {
        return;
    }
    with open(path, encoding="utf-8") as f {
        data: dict[str, any] = json.load(f);
    }
    self.shelves = [Shelf(id=str(s["id"]), name=str(s["name"])) for s in data.get("shelves", [])];
    self.notes = [note_from_data(n) for n in data.get("notes", [])];
    self.recent = [str(r) for r in data.get("recent", [])];
    self.chosen = str(data.get("chosen", ""));
    self.next_id = int(data.get("next_id", 1));
}

impl Library.save {
    os.makedirs(self.home, exist_ok=True);
    data = {
        "shelves": [shelf_to_data(s) for s in self.shelves],
        "notes": [note_to_data(n) for n in self.notes],
        "recent": self.recent,
        "chosen": self.chosen,
        "next_id": self.next_id,
    };
    path = os.path.join(self.home, "library.json");
    part = path + ".part";
    with open(part, "w", encoding="utf-8") as f {
        json.dump(data, f, indent=1);
        f.flush();
        os.fsync(f.fileno());
    }
    os.replace(part, path);
}

impl Library.fresh_id(prefix: str) -> str {
    made = f"{prefix}{self.next_id}";
    self.next_id += 1;
    return made;
}

impl Library.shelf(shelf_id: str) -> Shelf | None {
    for s in self.shelves {
        if s.id == shelf_id {
            return s;
        }
    }
    return None;
}

impl Library.note(note_id: str) -> Note | None {
    for n in self.notes {
        if n.id == note_id {
            return n;
        }
    }
    return None;
}

impl Library.counted -> list[Shelf] {
    counts: dict[str, int] = {};
    for n in self.notes {
        counts[n.shelf] = counts.get(n.shelf, 0) + 1;
    }
    return [Shelf(id=s.id, name=s.name, count=counts.get(s.id, 0)) for s in self.shelves];
}

impl Library.add_shelf(name: str) -> Shelf {
    made = Shelf(id=self.fresh_id("s"), name=clean_name(name, "New Shelf"));
    self.shelves.append(made);
    if not self.chosen {
        self.chosen = made.id;
    }
    self.save();
    return made;
}

impl Library.rename_shelf(shelf_id: str, name: str) -> Shelf {
    found = self.shelf(shelf_id);
    if found is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    found.name = clean_name(name, found.name);
    self.save();
    return found;
}

impl Library.delete_shelf(shelf_id: str) {
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    for n in [n for n in self.notes if n.shelf == shelf_id] {
        shutil.rmtree(os.path.join(self.home, "attachments", n.id), ignore_errors=True);
    }
    gone = [n.id for n in self.notes if n.shelf == shelf_id];
    self.notes = [n for n in self.notes if n.shelf != shelf_id];
    self.recent = [r for r in self.recent if r not in gone];
    self.shelves = [s for s in self.shelves if s.id != shelf_id];
    if self.chosen == shelf_id {
        self.chosen = self.shelves[0].id if self.shelves else "";
    }
    self.save();
}

impl Library.choose(shelf_id: str) {
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    if self.chosen != shelf_id {
        self.chosen = shelf_id;
        self.save();
    }
}

impl Library.add_note(shelf_id: str, title: str = "", text: str = "") -> Note {
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    made = Note(
        id=self.fresh_id("n"), shelf=shelf_id, title=title.strip(), text=text, changed=time.time()
    );
    self.notes.append(made);
    self.save();
    return made;
}

impl Library.edit_note(note_id: str, title: str, text: str) -> Note {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    if found.title != title or found.text != text {
        found.title = title;
        found.text = text;
        found.changed = time.time();
        self.save();
    }
    return found;
}

impl Library.move_note(note_id: str, shelf_id: str) -> Note {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    if found.shelf != shelf_id {
        found.shelf = shelf_id;
        found.changed = time.time();
        self.save();
    }
    return found;
}

impl Library.delete_note(note_id: str) {
    if self.note(note_id) is None {
        raise KeyError(f"no note {note_id}");
    }
    self.notes = [n for n in self.notes if n.id != note_id];
    self.recent = [r for r in self.recent if r != note_id];
    shutil.rmtree(os.path.join(self.home, "attachments", note_id), ignore_errors=True);
    self.save();
}

impl Library.notes_on(shelf_id: str) -> list[Note] {
    return sorted(
        [n for n in self.notes if n.shelf == shelf_id], key=lambda (n: Note) -> float { -n.changed }
    );
}

impl Library.search(words: str) -> list[Note] {
    wanted = words.lower().split();
    if not wanted {
        return [];
    }
    return sorted(
        [n for n in self.notes if matches(n, wanted)], key=lambda (n: Note) -> float { -n.changed }
    );
}

impl Library.opened(note_id: str) {
    if self.note(note_id) is None {
        raise KeyError(f"no note {note_id}");
    }
    self.recent = ([note_id] + [r for r in self.recent if r != note_id])[:RECENT_LIMIT];
    self.save();
}

impl Library.recent_notes -> list[Note] {
    found: list[Note] = [];
    for r in self.recent {
        n = self.note(r);
        if n is not None {
            found.append(n);
        }
    }
    return found;
}

impl Library.attach(note_id: str, path: str) -> Attachment {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    if not os.path.isfile(path) {
        raise ValueError(f"{path} is not a file");
    }
    made_id = self.fresh_id("a");
    name = os.path.basename(path);
    folder = os.path.join(self.home, "attachments", note_id);
    os.makedirs(folder, exist_ok=True);
    file = os.path.join(note_id, f"{made_id}-{name}");
    shutil.copyfile(path, os.path.join(self.home, "attachments", file));
    made = Attachment(
        id=made_id,
        name=name,
        size=os.path.getsize(os.path.join(self.home, "attachments", file)),
        file=file,
    );
    found.attachments = found.attachments + [made];
    found.changed = time.time();
    self.save();
    return made;
}

impl Library.detach(note_id: str, attachment_id: str) {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    kept: list[Attachment] = [];
    for a in found.attachments {
        if a.id == attachment_id {
            path = os.path.join(self.home, "attachments", a.file);
            if os.path.exists(path) {
                os.remove(path);
            }
        } else {
            kept.append(a);
        }
    }
    if len(kept) == len(found.attachments) {
        raise KeyError(f"no attachment {attachment_id}");
    }
    found.attachments = kept;
    found.changed = time.time();
    self.save();
}

impl Library.attachment_path(note_id: str, attachment_id: str) -> str {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    for a in found.attachments {
        if a.id == attachment_id {
            return os.path.join(self.home, "attachments", a.file);
        }
    }
    raise KeyError(f"no attachment {attachment_id}");
}

impl Library.shelf_for_new(beside: str = "") -> Shelf {
    near = self.note(beside) if beside else None;
    if near is not None {
        found = self.shelf(near.shelf);
        if found is not None {
            return found;
        }
    }
    chosen = self.shelf(self.chosen) if self.chosen else None;
    if chosen is not None {
        return chosen;
    }
    if self.shelves {
        return self.shelves[0];
    }
    return self.add_shelf("Notes");
}
