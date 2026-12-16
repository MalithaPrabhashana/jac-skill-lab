impl Store.postinit {
    self.lock = threading.Lock();
    os.makedirs(self.files_folder(), exist_ok=True);
    db = self.connect();
    try {
        db.executescript(SCHEMA);
        db.commit();
    } finally {
        db.close();
    }
}

impl Store.db_path -> str {
    return os.path.join(self.folder, "shelfnote.db");
}

impl Store.files_folder -> str {
    return os.path.join(self.folder, "attachments");
}

impl Store.connect -> sqlite3.Connection {
    db = sqlite3.connect(self.db_path(), timeout=10.0);
    db.execute("PRAGMA foreign_keys = ON");
    return db;
}

impl Store.shelves -> list[Shelf] {
    db = self.connect();
    try {
        rows = db.execute(
            "SELECT s.id, s.name, COUNT(n.id) FROM shelf s LEFT JOIN note n ON n.shelf_id = s.id "
            "GROUP BY s.id ORDER BY s.name COLLATE NOCASE, s.id",
        ).fetchall();
        return [Shelf(id=r[0], name=r[1], count=r[2]) for r in rows];
    } finally {
        db.close();
    }
}

impl Store.shelf(shelf_id: int) -> Shelf | None {
    for s in self.shelves() {
        if s.id == shelf_id {
            return s;
        }
    }
    return None;
}

impl Store.add_shelf(name: str) -> Shelf {
    clean = shelf_name(name);
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute("INSERT INTO shelf (name) VALUES (?)", (clean,));
            db.commit();
            return Shelf(id=int(cur.lastrowid), name=clean, count=0);
        } finally {
            db.close();
        }
    }
}

impl Store.rename_shelf(shelf_id: int, name: str) -> Shelf {
    clean = shelf_name(name);
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute("UPDATE shelf SET name = ? WHERE id = ?", (clean, shelf_id));
            db.commit();
            if cur.rowcount == 0 {
                raise KeyError(f"no shelf {shelf_id}");
            }
        } finally {
            db.close();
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
        db = self.connect();
        try {
            ids = [
                int(r[0])
                for r in db.execute(
                    "SELECT a.id FROM attachment a JOIN note n ON a.note_id = n.id WHERE "
                    "n.shelf_id = ?",
                    (shelf_id,),
                ).fetchall()
            ];
            cur = db.execute("DELETE FROM shelf WHERE id = ?", (shelf_id,));
            db.commit();
            if cur.rowcount == 0 {
                raise KeyError(f"no shelf {shelf_id}");
            }
        } finally {
            db.close();
        }
    }
    for a in ids {
        self.drop_files(a);
    }
}

impl Store.notes(shelf_id: int) -> list[NoteInfo] {
    db = self.connect();
    try {
        rows = db.execute(
            "SELECT id, shelf_id, title, body, changed FROM note WHERE shelf_id = ? ORDER BY "
            "changed DESC, id DESC",
            (shelf_id,),
        ).fetchall();
        return [info_of(r) for r in rows];
    } finally {
        db.close();
    }
}

impl Store.note(note_id: int) -> Note | None {
    db = self.connect();
    try {
        r = db.execute(
            "SELECT id, shelf_id, title, body, changed FROM note WHERE id = ?", (note_id,)
        ).fetchone();
        if r is None {
            return None;
        }
        return Note(id=r[0], shelf_id=r[1], title=r[2], text=r[3], changed=r[4]);
    } finally {
        db.close();
    }
}

impl Store.must_note(note_id: int) -> Note {
    found = self.note(note_id);
    if found is None {
        raise KeyError(f"no note {note_id}");
    }
    return found;
}

impl Store.add_note(shelf_id: int, title: str = "", text: str = "") -> Note {
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    now = time.time();
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute(
                "INSERT INTO note (shelf_id, title, body, changed) VALUES (?, ?, ?, ?)",
                (shelf_id, title, text, now),
            );
            db.commit();
            return Note(
                id=int(cur.lastrowid), shelf_id=shelf_id, title=title, text=text, changed=now
            );
        } finally {
            db.close();
        }
    }
}

impl Store.edit_note(note_id: int, title: str, text: str) -> Note {
    was = self.must_note(note_id);
    if was.title == title and was.text == text {
        return was;
    }
    self.write_note(
        note_id,
        "UPDATE note SET title = ?, body = ?, changed = ? WHERE id = ?",
        (title, text, time.time(), note_id),
    );
    return self.must_note(note_id);
}

impl Store.move_note(note_id: int, shelf_id: int) -> Note {
    if self.shelf(shelf_id) is None {
        raise KeyError(f"no shelf {shelf_id}");
    }
    was = self.must_note(note_id);
    if was.shelf_id == shelf_id {
        return was;
    }
    self.write_note(
        note_id,
        "UPDATE note SET shelf_id = ?, changed = ? WHERE id = ?",
        (shelf_id, time.time(), note_id),
    );
    return self.must_note(note_id);
}

impl Store.write_note(note_id: int, sql: str, values: tuple[any, ...]) {
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute(sql, values);
            db.commit();
            if cur.rowcount == 0 {
                raise KeyError(f"no note {note_id}");
            }
        } finally {
            db.close();
        }
    }
}

impl Store.delete_note(note_id: int) {
    ids = [a.id for a in self.attachments(note_id)];
    self.write_note(note_id, "DELETE FROM note WHERE id = ?", (note_id,));
    for a in ids {
        self.drop_files(a);
    }
}

impl Store.search(words: str) -> list[NoteInfo] {
    terms = [w.lower() for w in words.split()];
    if not terms {
        return [];
    }
    clauses = " AND ".join([
        "(instr(lower(title), ?) > 0 OR instr(lower(body), ?) > 0)"
        for _ in terms
    ]);
    values: list[str] = [];
    for t in terms {
        values = values + [t, t];
    }
    db = self.connect();
    try {
        rows = db.execute(
            f"SELECT id, shelf_id, title, body, changed FROM note WHERE {clauses} ORDER BY changed "
            f"DESC, id DESC",
            tuple(values),
        ).fetchall();
        return [info_of(r) for r in rows];
    } finally {
        db.close();
    }
}

impl Store.opened(note_id: int) {
    self.must_note(note_id);
    with self.lock {
        db = self.connect();
        try {
            top = db.execute("SELECT COALESCE(MAX(place), 0) FROM recent").fetchone()[0];
            db.execute(
                "INSERT INTO recent (note_id, place) VALUES (?, ?) ON CONFLICT(note_id) DO UPDATE "
                "SET place = excluded.place",
                (note_id, int(top) + 1),
            );
            db.execute(
                "DELETE FROM recent WHERE note_id NOT IN (SELECT note_id FROM recent ORDER BY "
                "place DESC LIMIT ?)",
                (RECENT_KEPT,),
            );
            db.commit();
        } finally {
            db.close();
        }
    }
}

impl Store.recent -> list[NoteInfo] {
    db = self.connect();
    try {
        rows = db.execute(
            "SELECT n.id, n.shelf_id, n.title, n.body, n.changed FROM recent r JOIN note n ON n.id "
            "= r.note_id ORDER BY r.place DESC LIMIT ?",
            (RECENT_KEPT,),
        ).fetchall();
        return [info_of(r) for r in rows];
    } finally {
        db.close();
    }
}

impl Store.attach(note_id: int, path: str) -> Attachment {
    self.must_note(note_id);
    if not os.path.isfile(path) {
        raise ValueError(f"not a file: {path}");
    }
    name = os.path.basename(path);
    size = os.path.getsize(path);
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute(
                "INSERT INTO attachment (note_id, name, size) VALUES (?, ?, ?)",
                (note_id, name, size),
            );
            kept = int(cur.lastrowid);
            where = os.path.join(self.files_folder(), str(kept));
            os.makedirs(where, exist_ok=True);
            try {
                shutil.copyfile(path, os.path.join(where, name));
            } except OSError as e {
                db.rollback();
                shutil.rmtree(where, ignore_errors=True);
                raise e;
            }
            db.commit();
            return Attachment(id=kept, note_id=note_id, name=name, size=size);
        } finally {
            db.close();
        }
    }
}

impl Store.attachments(note_id: int) -> list[Attachment] {
    db = self.connect();
    try {
        rows = db.execute(
            "SELECT id, note_id, name, size FROM attachment WHERE note_id = ? ORDER BY id",
            (note_id,),
        ).fetchall();
        return [Attachment(id=r[0], note_id=r[1], name=r[2], size=r[3]) for r in rows];
    } finally {
        db.close();
    }
}

impl Store.attachment(attachment_id: int) -> Attachment | None {
    db = self.connect();
    try {
        r = db.execute(
            "SELECT id, note_id, name, size FROM attachment WHERE id = ?", (attachment_id,)
        ).fetchone();
        if r is None {
            return None;
        }
        return Attachment(id=r[0], note_id=r[1], name=r[2], size=r[3]);
    } finally {
        db.close();
    }
}

impl Store.attachment_path(attachment_id: int) -> str {
    found = self.attachment(attachment_id);
    if found is None {
        raise KeyError(f"no attachment {attachment_id}");
    }
    return os.path.join(self.files_folder(), str(found.id), found.name);
}

impl Store.remove_attachment(attachment_id: int) {
    with self.lock {
        db = self.connect();
        try {
            cur = db.execute("DELETE FROM attachment WHERE id = ?", (attachment_id,));
            db.commit();
            if cur.rowcount == 0 {
                raise KeyError(f"no attachment {attachment_id}");
            }
        } finally {
            db.close();
        }
    }
    self.drop_files(attachment_id);
}

impl Store.drop_files(attachment_id: int) {
    shutil.rmtree(os.path.join(self.files_folder(), str(attachment_id)), ignore_errors=True);
}

impl shelf_name(name: str) -> str {
    clean = name.strip();
    if clean == "" {
        raise ValueError("a shelf needs a name");
    }
    return clean;
}

impl snippet_of(text: str) -> str {
    flat = " ".join(text.split());
    return flat if len(flat) <= 120 else flat[:119] + "…";
}

impl info_of(r: tuple[any, ...]) -> NoteInfo {
    return NoteInfo(id=r[0], shelf_id=r[1], title=r[2], snippet=snippet_of(r[3]), changed=r[4]);
}

impl shared_store -> Store {
    with opening {
        found = the_store;
        if found is None {
            found = Store(folder=data_dir());
            the_store = found;
        }
        return found;
    }
}

impl Store.clear_recent {
    with self.lock {
        db = self.connect();
        try {
            db.execute("DELETE FROM recent");
            db.commit();
        } finally {
            db.close();
        }
    }
}

impl Store.shelf_for_new_note(shelf_id: int) -> int {
    if self.shelf(shelf_id) is not None {
        return shelf_id;
    }
    known = self.shelves();
    return known[0].id if known else self.add_shelf("Notes").id;
}

impl Store.attach_all(note_id: int, paths: list[str]) -> list[str] {
    left_out: list[str] = [];
    for path in paths {
        try {
            self.attach(note_id, path);
        } except (ValueError, OSError) {
            left_out.append(os.path.basename(path.rstrip(os.sep)) or path);
        }
    }
    return left_out;
}
