impl open_store(home: str) -> Store {
    os.makedirs(os.path.join(home, "attachments"), exist_ok=True);
    db = sqlite3.connect(os.path.join(home, "shelfnote.db"), check_same_thread=False);
    db.execute("PRAGMA foreign_keys = ON");
    db.executescript("""
        CREATE TABLE IF NOT EXISTS shelves (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL
        );
        CREATE TABLE IF NOT EXISTS notes (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            shelf_id INTEGER NOT NULL REFERENCES shelves(id) ON DELETE CASCADE,
            title TEXT NOT NULL,
            body TEXT NOT NULL,
            changed REAL NOT NULL
        );
        CREATE TABLE IF NOT EXISTS recent (
            note_id INTEGER PRIMARY KEY REFERENCES notes(id) ON DELETE CASCADE,
            opened INTEGER NOT NULL
        );
        CREATE TABLE IF NOT EXISTS attachments (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
            name TEXT NOT NULL,
            size INTEGER NOT NULL,
            file TEXT NOT NULL
        );
        """);
    db.commit();
    return Store(home=home, db=db, lock=threading.Lock());
}

impl default_home -> str {
    given = os.environ.get("JAC_SHELFNOTE_DATA", "");
    if given != "" {
        return given;
    }
    home = os.path.expanduser("~");
    if sys.platform == "darwin" {
        return os.path.join(home, "Library", "Application Support", "Shelfnote");
    }
    if sys.platform == "win32" {
        return os.path.join(os.environ.get("APPDATA", home), "Shelfnote");
    }
    xdg = os.environ.get("XDG_DATA_HOME", "");
    return os.path.join(xdg if xdg != "" else os.path.join(home, ".local", "share"), "shelfnote");
}

impl clean_name(name: str) -> str {
    return " ".join(name.split());
}

impl note_of(row: any) -> Note {
    return Note(
        id=int(row[0]),
        shelf_id=int(row[1]),
        title=str(row[2]),
        text=str(row[3]),
        changed=float(row[4]),
    );
}

impl attachment_of(home: str, row: any) -> Attachment {
    return Attachment(
        id=int(row[0]),
        note_id=int(row[1]),
        name=str(row[2]),
        size=int(row[3]),
        path=os.path.join(home, "attachments", str(row[4])),
    );
}

impl matches(note: Note, words: list[str]) -> bool {
    hay = (note.title + "\n" + note.text).casefold();
    for word in words {
        if word not in hay {
            return False;
        }
    }
    return True;
}

impl Store.shelves -> list[Shelf] {
    with self.lock {
        rows = self.db.execute(
            "SELECT s.id, s.name, COUNT(n.id) FROM shelves s LEFT JOIN notes n ON n.shelf_id = "
            "s.id GROUP BY s.id ORDER BY s.name COLLATE NOCASE, s.id",
        ).fetchall();
    }
    return [Shelf(id=int(r[0]), name=str(r[1]), count=int(r[2])) for r in rows];
}

impl Store.shelf(shelf_id: int) -> Shelf | None {
    for s in self.shelves() {
        if s.id == shelf_id {
            return s;
        }
    }
    return None;
}

impl Store._shelf_name(name: str, other_than: int) -> str {
    clean = clean_name(name);
    if clean == "" {
        raise ValueError("A shelf needs a name.");
    }
    taken = self.db.execute(
        "SELECT name FROM shelves WHERE name = ? COLLATE NOCASE AND id != ?", (clean, other_than)
    ).fetchone();
    if taken is not None {
        raise ValueError(f"There is a shelf named “{taken[0]}” already.");
    }
    return clean;
}

impl Store._must_shelf(shelf_id: int) {
    if self.db.execute("SELECT 1 FROM shelves WHERE id = ?", (shelf_id,)).fetchone() is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
}

impl Store._must_note(note_id: int) -> Note {
    row = self.db.execute(
        "SELECT id, shelf_id, title, body, changed FROM notes WHERE id = ?", (note_id,)
    ).fetchone();
    if row is None {
        raise KeyError(f"no note {note_id}");
    }
    return note_of(row);
}

impl Store.add_shelf(name: str) -> Shelf {
    with self.lock {
        clean = self._shelf_name(name, 0);
        with self.db {
            cur = self.db.execute("INSERT INTO shelves (name) VALUES (?)", (clean,));
        }
        made = int(cur.lastrowid);
    }
    return Shelf(id=made, name=clean, count=0);
}

impl Store.rename_shelf(shelf_id: int, name: str) -> Shelf {
    with self.lock {
        self._must_shelf(shelf_id);
        clean = self._shelf_name(name, shelf_id);
        with self.db {
            self.db.execute("UPDATE shelves SET name = ? WHERE id = ?", (clean, shelf_id));
        }
    }
    found = self.shelf(shelf_id);
    if found is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    return found;
}

impl Store.delete_shelf(shelf_id: int) {
    with self.lock {
        self._must_shelf(shelf_id);
        held = [
            int(r[0])
            for r in self.db.execute(
                "SELECT id FROM notes WHERE shelf_id = ?", (shelf_id,)
            ).fetchall()
        ];
        with self.db {
            self.db.execute("DELETE FROM shelves WHERE id = ?", (shelf_id,));
        }
        self._drop_files(held);
    }
}

impl Store.notes(shelf_id: int) -> list[Note] {
    with self.lock {
        rows = self.db.execute(
            "SELECT id, shelf_id, title, body, changed FROM notes WHERE shelf_id = ? ORDER BY "
            "changed DESC, id DESC",
            (shelf_id,),
        ).fetchall();
    }
    return [note_of(r) for r in rows];
}

impl Store.note(note_id: int) -> Note | None {
    with self.lock {
        try {
            return self._must_note(note_id);
        } except KeyError {
            return None;
        }
    }
}

impl Store.add_note(shelf_id: int, title: str = "", text: str = "") -> Note {
    with self.lock {
        self._must_shelf(shelf_id);
        now = time.time();
        with self.db {
            cur = self.db.execute(
                "INSERT INTO notes (shelf_id, title, body, changed) VALUES (?, ?, ?, ?)",
                (shelf_id, title, text, now),
            );
        }
        return Note(id=int(cur.lastrowid), shelf_id=shelf_id, title=title, text=text, changed=now);
    }
}

impl Store.edit_note(note_id: int, title: str, text: str) -> Note {
    with self.lock {
        was = self._must_note(note_id);
        if was.title == title and was.text == text {
            return was;
        }
        now = time.time();
        with self.db {
            self.db.execute(
                "UPDATE notes SET title = ?, body = ?, changed = ? WHERE id = ?",
                (title, text, now, note_id),
            );
        }
        return Note(id=note_id, shelf_id=was.shelf_id, title=title, text=text, changed=now);
    }
}

impl Store.move_note(note_id: int, shelf_id: int) -> Note {
    with self.lock {
        was = self._must_note(note_id);
        self._must_shelf(shelf_id);
        with self.db {
            self.db.execute("UPDATE notes SET shelf_id = ? WHERE id = ?", (shelf_id, note_id));
        }
        return Note(
            id=note_id, shelf_id=shelf_id, title=was.title, text=was.text, changed=was.changed
        );
    }
}

impl Store.delete_note(note_id: int) {
    with self.lock {
        self._must_note(note_id);
        with self.db {
            self.db.execute("DELETE FROM notes WHERE id = ?", (note_id,));
        }
        self._drop_files([note_id]);
    }
}

impl Store.search(words: str) -> list[Note] {
    wanted = [w.casefold() for w in words.split()];
    if not wanted {
        return [];
    }
    with self.lock {
        rows = self.db.execute(
            "SELECT id, shelf_id, title, body, changed FROM notes ORDER BY changed DESC, id DESC"
        ).fetchall();
    }
    return [n for n in [note_of(r) for r in rows] if matches(n, wanted)];
}

impl Store.opened(note_id: int) {
    with self.lock {
        self._must_note(note_id);
        top = self.db.execute("SELECT COALESCE(MAX(opened), 0) FROM recent").fetchone();
        with self.db {
            self.db.execute(
                "INSERT INTO recent (note_id, opened) VALUES (?, ?) ON CONFLICT(note_id) DO UPDATE "
                "SET opened = excluded.opened",
                (note_id, int(top[0]) + 1),
            );
            self.db.execute(
                "DELETE FROM recent WHERE note_id NOT IN (SELECT note_id FROM recent ORDER BY "
                "opened DESC LIMIT ?)",
                (RECENT_KEPT,),
            );
        }
    }
}

impl Store.recent -> list[Note] {
    with self.lock {
        rows = self.db.execute(
            "SELECT n.id, n.shelf_id, n.title, n.body, n.changed FROM recent r JOIN notes n ON "
            "n.id = r.note_id ORDER BY r.opened DESC LIMIT ?",
            (RECENT_KEPT,),
        ).fetchall();
    }
    return [note_of(r) for r in rows];
}

impl Store.attach(note_id: int, source: str) -> Attachment {
    if not os.path.isfile(source) {
        raise ValueError(f"“{os.path.basename(source)}” is not a file.");
    }
    name = os.path.basename(source);
    with self.lock {
        self._must_note(note_id);
        with self.db {
            cur = self.db.execute(
                "INSERT INTO attachments (note_id, name, size, file) VALUES (?, ?, 0, '')",
                (note_id, name),
            );
            made = int(cur.lastrowid);
            kept = os.path.join(str(note_id), f"{made}-{name}");
            target = os.path.join(self.home, "attachments", kept);
            os.makedirs(os.path.dirname(target), exist_ok=True);
            shutil.copyfile(source, target);
            size = os.path.getsize(target);
            self.db.execute(
                "UPDATE attachments SET size = ?, file = ? WHERE id = ?", (size, kept, made)
            );
        }
    }
    return Attachment(id=made, note_id=note_id, name=name, size=size, path=target);
}

impl Store.attachments(note_id: int) -> list[Attachment] {
    with self.lock {
        rows = self.db.execute(
            "SELECT id, note_id, name, size, file FROM attachments WHERE note_id = ? AND file != "
            "'' ORDER BY id",
            (note_id,),
        ).fetchall();
    }
    return [attachment_of(self.home, r) for r in rows];
}

impl Store.attachment(attachment_id: int) -> Attachment | None {
    with self.lock {
        row = self.db.execute(
            "SELECT id, note_id, name, size, file FROM attachments WHERE id = ? AND file != ''",
            (attachment_id,),
        ).fetchone();
    }
    return None if row is None else attachment_of(self.home, row);
}

impl Store.detach(attachment_id: int) {
    found = self.attachment(attachment_id);
    if found is None {
        raise KeyError(f"no attachment {attachment_id}");
    }
    with self.lock {
        with self.db {
            self.db.execute("DELETE FROM attachments WHERE id = ?", (attachment_id,));
        }
        if os.path.isfile(found.path) {
            os.remove(found.path);
        }
    }
}

impl Store._drop_files(note_ids: list[int]) {
    for note_id in note_ids {
        shutil.rmtree(os.path.join(self.home, "attachments", str(note_id)), ignore_errors=True);
    }
}

impl Store.close {
    with self.lock {
        self.db.close();
    }
}

impl Store.attach_paths(note_id: int, paths: list[str]) -> list[str] {
    refused: list[str] = [];
    for path in paths {
        try {
            self.attach(note_id, path);
        } except ValueError {
            refused.append(os.path.basename(os.path.normpath(path)));
        } except OSError as e {
            refused.append(os.path.basename(os.path.normpath(path)));
            print(f"shelfnote: could not attach {path}: {e}", file=sys.stderr);
        }
    }
    return refused;
}

impl drop_problem(refused: list[str]) -> str {
    if not refused {
        return "";
    }
    names = ", ".join([f"“{r}”" for r in refused]);
    return f"Only files can be attached: {names} could not be.";
}
