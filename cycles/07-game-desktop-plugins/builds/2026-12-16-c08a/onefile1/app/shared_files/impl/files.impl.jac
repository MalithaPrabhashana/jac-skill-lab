impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), size=int(r[1]), ctype=str(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl SharedFiles.postinit {
    self.db = None;
}

impl SharedFiles.open(host: dyn Host) {
    self.db = open_shared(self.path, host.data_dir(), self.busy_seconds);
    if self.piece_bytes < 1 or self.piece_bytes > MOST_PIECE {
        raise DataError(
            self.kept().path,
            f"piece_bytes is {self.piece_bytes}: it must be from 1 to {MOST_PIECE}",
        );
    }
}

impl SharedFiles.kept -> SharedDb {
    if self.db is None {
        raise RuntimeError("shared_files was asked for a file before it was opened");
    }
    return self.db;
}

impl SharedFiles.kept_as -> str {
    return self.kept().path;
}

impl SharedFiles.piece -> int {
    return self.piece_bytes;
}

impl SharedFiles.known(id: str) -> Kept | None {
    r = self.kept().one(f"SELECT {COLUMNS} FROM files WHERE id = ?", [id]);
    return kept_of(r) if r is not None else None;
}

impl SharedFiles.begin(id: str, ctype: str) {
    db = self.kept();
    with db {
        if self.known(id) is not None {
            raise ValueError(f"the file {id} is kept already");
        }
        db.run(
            "INSERT INTO files (id, ctype, size, made, whole) VALUES (?, ?, 0, ?, 0)",
            [id, ctype, time.time()],
        );
    }
}

impl SharedFiles.append(id: str, offset: int, piece: bytes) -> int {
    db = self.kept();
    with db {
        k = self.known(id);
        if k is None or k.whole {
            raise LookupError(f"no file {id} is being written");
        }
        if offset != k.size or len(piece) == 0 {
            return k.size;
        }
        db.run("INSERT INTO file_pieces (id, at, data) VALUES (?, ?, ?)", [id, offset, piece]);
        size = offset + len(piece);
        db.run("UPDATE files SET size = ? WHERE id = ?", [size, id]);
        return size;
    }
}

impl SharedFiles.finish(id: str) -> Kept {
    db = self.kept();
    with db {
        k = self.known(id);
        if k is None {
            raise LookupError(f"no file {id}");
        }
        if not k.whole {
            db.run("UPDATE files SET whole = 1 WHERE id = ?", [id]);
            k.whole = True;
        }
        return k;
    }
}

impl SharedFiles.stat(id: str) -> Kept | None {
    return self.known(id);
}

impl SharedFiles.read(id: str, start: int, most: int) -> bytes {
    db = self.kept();
    with db.snapshot() {
        k = self.known(id);
        if k is None or not k.whole {
            raise LookupError(f"no file {id}");
        }
        if start >= k.size or most <= 0 or start < 0 {
            return b"";
        }
        end = min(k.size, start + most);
        parts: list[bytes] = [];
        for r in db.rows(
            "SELECT at, data FROM file_pieces WHERE id = ? AND at < ? AND at + length(data) > ? "
            "ORDER BY at",
            [id, end, start],
        ) {
            at = int(r[0]);
            data: bytes = r[1];
            parts.append(data[max(0, start - at):min(len(data), end - at)]);
        }
        return b"".join(parts);
    }
}

impl SharedFiles.drop(ids: list[str]) {
    db = self.kept();
    for id in ids {
        with db {
            db.run("DELETE FROM file_pieces WHERE id = ?", [id]);
            db.run("DELETE FROM files WHERE id = ?", [id]);
        }
    }
}

impl SharedFiles.every -> Iterator[Kept] {
    all = [kept_of(r) for r in self.kept().rows(f"SELECT {COLUMNS} FROM files ORDER BY made")];
    for k in all {
        yield k;
    }
}
