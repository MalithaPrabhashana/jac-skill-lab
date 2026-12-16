impl Store.open(home: str) {
    with self.lock {
        os.makedirs(os.path.join(home, "attachments"), exist_ok=True);
        db = sqlite3.connect(os.path.join(home, "shelfnote.db"), check_same_thread=False);
        db.execute("PRAGMA foreign_keys = ON");
        db.executescript("""
            CREATE TABLE IF NOT EXISTS shelves (
                id INTEGER PRIMARY KEY,
                name TEXT NOT NULL
            );
            CREATE TABLE IF NOT EXISTS notes (
                id INTEGER PRIMARY KEY,
                shelf_id INTEGER NOT NULL REFERENCES shelves(id) ON DELETE CASCADE,
                title TEXT NOT NULL,
                body TEXT NOT NULL,
                changed REAL NOT NULL
            );
            CREATE TABLE IF NOT EXISTS recent (
                note_id INTEGER PRIMARY KEY REFERENCES notes(id) ON DELETE CASCADE,
                seq INTEGER NOT NULL
            );
            CREATE TABLE IF NOT EXISTS attachments (
                id INTEGER PRIMARY KEY,
                note_id INTEGER NOT NULL REFERENCES notes(id) ON DELETE CASCADE,
                name TEXT NOT NULL,
                size INTEGER NOT NULL
            );
            CREATE TABLE IF NOT EXISTS settings (
                name TEXT PRIMARY KEY,
                value TEXT NOT NULL
            );
            """);
        db.commit();
        self.home = home;
        self.db = db;
    }
}

impl Store.close {
    with self.lock {
        if self.db is not None {
            self.db.close();
            self.db = None;
        }
    }
}

impl Store.conn -> sqlite3.Connection {
    db = self.db;
    if db is None {
        raise StoreClosed("the store is not open");
    }
    return db;
}

impl Store.shelves -> list[Shelf] {
    with self.lock {
        rows = self.conn().execute(
            "SELECT s.id, s.name, COUNT(n.id) FROM shelves s LEFT JOIN notes n ON n.shelf_id = "
            "s.id GROUP BY s.id ORDER BY s.name COLLATE NOCASE, s.id",
        ).fetchall();
        return [Shelf(id=int(r[0]), name=str(r[1]), count=int(r[2])) for r in rows];
    }
}

impl Store.shelf(id: int) -> Shelf {
    with self.lock {
        for s in self.shelves() {
            if s.id == id {
                return s;
            }
        }
        raise KeyError(f"no shelf {id}");
    }
}

impl Store.add_shelf(name: str) -> Shelf {
    with self.lock {
        clean = clean_name(name);
        db = self.conn();
        with db {
            cur = db.execute("INSERT INTO shelves (name) VALUES (?)", (clean,));
        }
        return self.shelf(int(cur.lastrowid));
    }
}

impl Store.rename_shelf(id: int, name: str) -> Shelf {
    with self.lock {
        clean = clean_name(name);
        self.shelf(id);
        db = self.conn();
        with db {
            db.execute("UPDATE shelves SET name = ? WHERE id = ?", (clean, id));
        }
        return self.shelf(id);
    }
}

impl Store.delete_shelf(id: int) {
    with self.lock {
        self.shelf(id);
        db = self.conn();
        for n in self.notes(id) {
            shutil.rmtree(os.path.join(self.home, "attachments", str(n.id)), ignore_errors=True);
        }
        with db {
            db.execute("DELETE FROM shelves WHERE id = ?", (id,));
        }
    }
}

impl Store.first_shelf -> Shelf {
    with self.lock {
        found = self.shelves();
        if found {
            return found[0];
        }
        return self.add_shelf("Notes");
    }
}

impl Store.notes(shelf_id: int) -> list[Note] {
    with self.lock {
        rows = self.conn().execute(
            "SELECT id, shelf_id, title, body, changed FROM notes WHERE shelf_id = ? ORDER BY "
            "changed DESC, id DESC",
            (shelf_id,),
        ).fetchall();
        return [note_of(r) for r in rows];
    }
}

impl Store.note(id: int) -> Note {
    with self.lock {
        row = self.conn().execute(
            "SELECT id, shelf_id, title, body, changed FROM notes WHERE id = ?", (id,)
        ).fetchone();
        if row is None {
            raise KeyError(f"no note {id}");
        }
        return note_of(row);
    }
}

impl Store.has_note(id: int) -> bool {
    with self.lock {
        return self.conn().execute("SELECT 1 FROM notes WHERE id = ?", (id,)).fetchone()
            is not None;
    }
}

impl Store.add_note(shelf_id: int, title: str = "", text: str = "") -> Note {
    with self.lock {
        self.shelf(shelf_id);
        db = self.conn();
        with db {
            cur = db.execute(
                "INSERT INTO notes (shelf_id, title, body, changed) VALUES (?, ?, ?, ?)",
                (shelf_id, title.strip(), text, time.time()),
            );
        }
        return self.note(int(cur.lastrowid));
    }
}

impl Store.edit_note(id: int, title: str, text: str) -> Note {
    with self.lock {
        was = self.note(id);
        clean = title.strip();
        if was.title == clean and was.text == text {
            return was;
        }
        db = self.conn();
        with db {
            db.execute(
                "UPDATE notes SET title = ?, body = ?, changed = ? WHERE id = ?",
                (clean, text, max(time.time(), was.changed), id),
            );
        }
        return self.note(id);
    }
}

impl Store.move_note(id: int, shelf_id: int) -> Note {
    with self.lock {
        was = self.note(id);
        self.shelf(shelf_id);
        if was.shelf_id == shelf_id {
            return was;
        }
        db = self.conn();
        with db {
            db.execute(
                "UPDATE notes SET shelf_id = ?, changed = ? WHERE id = ?",
                (shelf_id, max(time.time(), was.changed), id),
            );
        }
        return self.note(id);
    }
}

impl Store.delete_note(id: int) {
    with self.lock {
        self.note(id);
        db = self.conn();
        with db {
            db.execute("DELETE FROM notes WHERE id = ?", (id,));
        }
        shutil.rmtree(os.path.join(self.home, "attachments", str(id)), ignore_errors=True);
    }
}

impl Store.search(words: str) -> list[Note] {
    with self.lock {
        wanted = [w.casefold() for w in words.split()];
        rows = self.conn().execute(
            "SELECT id, shelf_id, title, body, changed FROM notes ORDER BY changed DESC, id DESC"
        ).fetchall();
        found: list[Note] = [];
        if not wanted {
            return found;
        }
        for r in rows {
            n = note_of(r);
            hay = (n.title + "\n" + n.text).casefold();
            if all([w in hay for w in wanted]) {
                found.append(n);
            }
        }
        return found;
    }
}

impl Store.opened(id: int) {
    with self.lock {
        self.note(id);
        db = self.conn();
        with db {
            db.execute(
                "INSERT OR REPLACE INTO recent (note_id, seq) VALUES (?, (SELECT "
                "COALESCE(MAX(seq), 0) + 1 FROM recent))",
                (id,),
            );
            db.execute(
                "DELETE FROM recent WHERE note_id NOT IN (SELECT note_id FROM recent ORDER BY seq "
                "DESC LIMIT ?)",
                (RECENT_KEPT,),
            );
        }
    }
}

impl Store.recent -> list[Note] {
    with self.lock {
        rows = self.conn().execute(
            "SELECT n.id, n.shelf_id, n.title, n.body, n.changed FROM recent r JOIN notes n ON "
            "n.id = r.note_id ORDER BY r.seq DESC LIMIT ?",
            (RECENT_KEPT,),
        ).fetchall();
        return [note_of(r) for r in rows];
    }
}

impl Store.attach(note_id: int, path: str) -> Attachment {
    with self.lock {
        self.note(note_id);
        if not os.path.isfile(path) {
            raise ValueError(f"{path} is not a file");
        }
        name = os.path.basename(path);
        db = self.conn();
        with db {
            cur = db.execute(
                "INSERT INTO attachments (note_id, name, size) VALUES (?, ?, ?)",
                (note_id, name, os.path.getsize(path)),
            );
        }
        id = int(cur.lastrowid);
        place = os.path.join(self.home, "attachments", str(note_id), str(id));
        try {
            os.makedirs(place, exist_ok=True);
            part = os.path.join(place, ".part");
            shutil.copyfile(path, part);
            os.replace(part, os.path.join(place, name));
            with db {
                db.execute(
                    "UPDATE attachments SET size = ? WHERE id = ?",
                    (os.path.getsize(os.path.join(place, name)), id),
                );
            }
        } except OSError as e {
            with db {
                db.execute("DELETE FROM attachments WHERE id = ?", (id,));
            }
            shutil.rmtree(place, ignore_errors=True);
            raise e;
        }
        return self.attachment(id);
    }
}

impl Store.attachments(note_id: int) -> list[Attachment] {
    with self.lock {
        rows = self.conn().execute(
            "SELECT id, note_id, name, size FROM attachments WHERE note_id = ? ORDER BY id",
            (note_id,),
        ).fetchall();
        return [
            Attachment(id=int(r[0]), note_id=int(r[1]), name=str(r[2]), size=int(r[3]))
            for r in rows
        ];
    }
}

impl Store.attachment(id: int) -> Attachment {
    with self.lock {
        r = self.conn().execute(
            "SELECT id, note_id, name, size FROM attachments WHERE id = ?", (id,)
        ).fetchone();
        if r is None {
            raise KeyError(f"no attachment {id}");
        }
        return Attachment(id=int(r[0]), note_id=int(r[1]), name=str(r[2]), size=int(r[3]));
    }
}

impl Store.attachment_path(id: int) -> str {
    with self.lock {
        a = self.attachment(id);
        return os.path.join(self.home, "attachments", str(a.note_id), str(a.id), a.name);
    }
}

impl Store.detach(id: int) {
    with self.lock {
        a = self.attachment(id);
        db = self.conn();
        with db {
            db.execute("DELETE FROM attachments WHERE id = ?", (id,));
        }
        shutil.rmtree(
            os.path.join(self.home, "attachments", str(a.note_id), str(a.id)), ignore_errors=True
        );
    }
}

impl Store.setting(name: str, fallback: str = "") -> str {
    with self.lock {
        row = self.conn().execute("SELECT value FROM settings WHERE name = ?", (name,)).fetchone();
        if row is None {
            return fallback;
        }
        return str(row[0]);
    }
}

impl Store.set_setting(name: str, value: str) {
    with self.lock {
        db = self.conn();
        with db {
            db.execute(
                "INSERT OR REPLACE INTO settings (name, value) VALUES (?, ?)", (name, value)
            );
        }
    }
}

impl data_dir -> str {
    chosen = os.environ.get("SHELFNOTE_DATA", "");
    if chosen {
        return os.path.abspath(os.path.expanduser(chosen));
    }
    home = os.path.expanduser("~");
    if sys.platform == "darwin" {
        return os.path.join(home, "Library", "Application Support", "Shelfnote");
    }
    if sys.platform == "win32" {
        return os.path.join(os.environ.get("APPDATA", home), "Shelfnote");
    }
    share = os.environ.get("XDG_DATA_HOME", "") or os.path.join(home, ".local", "share");
    return os.path.join(share, "shelfnote");
}

impl clean_name(name: str) -> str {
    clean = " ".join(name.split());
    if not clean {
        raise ValueError("a shelf needs a name");
    }
    if len(clean) > 80 {
        raise ValueError("a shelf's name is at most 80 characters");
    }
    return clean;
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
