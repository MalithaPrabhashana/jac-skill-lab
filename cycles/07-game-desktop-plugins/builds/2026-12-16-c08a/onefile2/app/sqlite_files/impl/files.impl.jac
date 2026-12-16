impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), size=int(r[1]), ctype=str(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl SqliteFiles.postinit {
    self.db = None;
    self.where = "";
}

impl SqliteFiles.open(host: dyn Host) {
    if self.piece_bytes < 1 or self.piece_bytes > 16777216 {
        raise ValueError(
            f"sqlite_files: piece_bytes is {self.piece_bytes}; it is from 1 to 16777216"
        );
    }
    self.where = shared_path(self.path, host.data_dir());
    self.db = open_shared(self.where, FILES_SCHEMA, self.busy_ms);
}

impl SqliteFiles.kept -> SharedDb {
    db = self.db;
    if db is None {
        raise RuntimeError("sqlite_files was asked for a file before it was opened");
    }
    return db;
}

impl SqliteFiles.kept_as -> str {
    return self.where;
}

impl SqliteFiles.piece -> int {
    return self.piece_bytes;
}

impl SqliteFiles.begin(id: str, ctype: str) {
    with self.kept().writing() as c {
        if c.execute("SELECT 1 FROM file_meta WHERE id = ?", [id]).fetchone() is not None {
            raise ValueError(f"the file {id} is kept already");
        }
        c.execute(
            "INSERT INTO file_meta (id, ctype, size, made, whole) VALUES (?, ?, 0, ?, 0)",
            [id, ctype, time.time()],
        );
    }
}

impl SqliteFiles.append(id: str, offset: int, piece: bytes) -> int {
    with self.kept().writing() as c {
        row = c.execute("SELECT size, whole FROM file_meta WHERE id = ?", [id]).fetchone();
        if row is None or row[1] != 0 {
            raise LookupError(f"no file {id} is being written");
        }
        size: int = row[0];
        if offset != size or len(piece) == 0 {
            return size;
        }
        c.execute(
            "INSERT INTO file_pieces (id, offset, len, data) VALUES (?, ?, ?, ?)",
            [id, offset, len(piece), piece],
        );
        c.execute("UPDATE file_meta SET size = ? WHERE id = ?", [offset + len(piece), id]);
        return offset + len(piece);
    }
}

impl SqliteFiles.finish(id: str) -> Kept {
    with self.kept().writing() as c {
        row = c.execute(f"SELECT {META_COLUMNS} FROM file_meta WHERE id = ?", [id]).fetchone();
        if row is None {
            raise LookupError(f"no file {id}");
        }
        k = kept_of(row);
        if not k.whole {
            c.execute("UPDATE file_meta SET whole = 1 WHERE id = ?", [id]);
            k.whole = True;
        }
        return k;
    }
}

impl SqliteFiles.stat(id: str) -> Kept | None {
    found = self.kept().rows(f"SELECT {META_COLUMNS} FROM file_meta WHERE id = ?", [id]);
    if len(found) == 0 {
        return None;
    }
    return kept_of(found[0]);
}

impl SqliteFiles.read(id: str, start: int, most: int) -> bytes {
    db = self.kept();
    found = db.rows("SELECT size, whole FROM file_meta WHERE id = ?", [id]);
    if len(found) == 0 or found[0][1] == 0 {
        raise LookupError(f"no file {id}");
    }
    size: int = found[0][0];
    if start >= size or most <= 0 {
        return b"";
    }
    end = min(size, start + most);
    pieces = db.rows(
        "SELECT offset, data FROM file_pieces WHERE id = ? AND offset < ? AND offset + len > ? "
        "ORDER BY offset",
        [id, end, start],
    );
    out = b"".join([bytes(p[1]) for p in pieces]);
    first: int = pieces[0][0] if len(pieces) > 0 else start;
    return bytes(out[start - first:end - first]);
}

impl SqliteFiles.drop(ids: list[str]) {
    with self.kept().writing() as c {
        for id in ids {
            c.execute("DELETE FROM file_pieces WHERE id = ?", [id]);
            c.execute("DELETE FROM file_meta WHERE id = ?", [id]);
        }
    }
}

impl SqliteFiles.every -> Iterator[Kept] {
    all = [
        kept_of(r)
        for r in self.kept().rows(f"SELECT {META_COLUMNS} FROM file_meta ORDER BY made")
    ];
    for k in all {
        yield k;
    }
}
