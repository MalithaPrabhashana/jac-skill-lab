impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), size=int(r[1]), ctype=str(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl known(db: any, id: str) -> Kept | None {
    for r in db.execute(RECORD + " where id = ?", [id]).fetchall() {
        return kept_of(r);
    }
    return None;
}

impl SqliteFiles.postinit {
    self.file = None;
}

impl SqliteFiles.opened -> SharedFile {
    f = self.file;
    if f is None {
        raise RuntimeError("sqlite_files is not open");
    }
    return f;
}

impl SqliteFiles.open(host: dyn Host) {
    if self.piece_size < 1 or self.piece_size > MOST_PIECE {
        raise ValueError(
            f"sqlite_files: piece_size is {self.piece_size}, and is from 1 to {MOST_PIECE} bytes"
        );
    }
    self.file = open_shared(file_path(self.path, host), FILE_TABLES, self.wait_ms);
}

impl SqliteFiles.kept_as -> str {
    f = self.file;
    if f is None {
        return self.path;
    }
    return f.path;
}

impl SqliteFiles.piece -> int {
    return self.piece_size;
}

impl SqliteFiles.begin(id: str, ctype: str) {
    def work(db: any) -> any {
        if known(db, id) is not None {
            raise ValueError(f"the file {id} is kept already");
        }
        db.execute(
            "insert into file_records (id, ctype, size, made, whole) values (?, ?, 0, ?, 0)",
            [id, ctype, time.time()],
        );
        return None;
    }
    self.opened().write(work);
}

impl SqliteFiles.append(id: str, offset: int, piece: bytes) -> int {
    def work(db: any) -> int {
        k = known(db, id);
        if k is None or k.whole {
            raise LookupError(f"no file {id} is being written");
        }
        if offset != k.size or len(piece) == 0 {
            return k.size;
        }
        db.execute("insert into file_pieces (id, at, data) values (?, ?, ?)", [id, offset, piece]);
        size = offset + len(piece);
        db.execute("update file_records set size = ? where id = ?", [size, id]);
        return size;
    }
    return int(self.opened().write(work));
}

impl SqliteFiles.finish(id: str) -> Kept {
    def work(db: any) -> Kept {
        k = known(db, id);
        if k is None {
            raise LookupError(f"no file {id}");
        }
        if not k.whole {
            db.execute("update file_records set whole = 1 where id = ?", [id]);
            k.whole = True;
        }
        return k;
    }
    return self.opened().write(work);
}

impl SqliteFiles.stat(id: str) -> Kept | None {
    def work(db: any) -> Kept | None {
        return known(db, id);
    }
    return self.opened().reading(work);
}

impl SqliteFiles.read(id: str, start: int, most: int) -> bytes {
    def work(db: any) -> bytes {
        k = known(db, id);
        if k is None or not k.whole {
            raise LookupError(f"no file {id}");
        }
        if start >= k.size or most <= 0 {
            return b"";
        }
        end = min(k.size, start + most);
        parts: list[bytes] = [];
        for r in db.execute(
            "select at, data from file_pieces where id = ? and at < ? and at + length(data) > ? "
            "order by at",
            [id, end, start],
        ).fetchall() {
            at = int(r[0]);
            data = bytes(r[1]);
            parts.append(data[max(0, start - at):min(len(data), end - at)]);
        }
        return b"".join(parts);
    }
    return self.opened().reading(work);
}

impl SqliteFiles.drop(ids: list[str]) {
    def work(db: any) -> any {
        for id in ids {
            db.execute("delete from file_pieces where id = ?", [id]);
            db.execute("delete from file_records where id = ?", [id]);
        }
        return None;
    }
    self.opened().write(work);
}

impl SqliteFiles.every -> Iterator[Kept] {
    all = [kept_of(r) for r in self.opened().rows(RECORD + " order by made, id")];
    for k in all {
        yield k;
    }
}
