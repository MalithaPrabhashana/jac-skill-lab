impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), size=int(r[1]), ctype=str(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl known(db: any, id: str) -> Kept | None {
    r = first_of(db, f"select {COLUMNS} from sf_files where id = ?", (id,));
    return kept_of(r) if r is not None else None;
}

impl SharedFiles.postinit {
    self.kept = None;
    self.where = "";
}

impl SharedFiles.open(host: dyn Host) {
    if self.piece_bytes < 1 or self.piece_bytes > MOST_PIECE {
        raise ValueError(
            f"shared_files: piece_bytes is from 1 to {MOST_PIECE}, not {self.piece_bytes}"
        );
    }
    if self.busy_ms < 0 {
        raise ValueError("shared_files: busy_ms is at least 0");
    }
    self.where = kept_at(self.path, host);
    self.kept = open_shared(self.where, PART, LAYOUT, TABLES, self.busy_ms);
}

impl SharedFiles.file -> Shared {
    k = self.kept;
    if k is None {
        raise RuntimeError("shared_files is used before it is opened");
    }
    return k;
}

impl SharedFiles.kept_as -> str {
    return self.where if self.where != "" else self.path;
}

impl SharedFiles.piece -> int {
    return self.piece_bytes;
}

impl SharedFiles.begin(id: str, ctype: str) {
    def make(db: any) -> any {
        if known(db, id) is not None {
            raise ValueError(f"the file {id} is kept already");
        }
        run(
            db,
            "insert into sf_files (id, type, size, made, whole) values (?, ?, 0, ?, 0)",
            (id, ctype, time.time()),
        );
        return None;
    }

    self.file().write(make);
}

impl SharedFiles.append(id: str, offset: int, piece: bytes) -> int {
    def add(db: any) -> any {
        k = known(db, id);
        if k is None or k.whole {
            raise LookupError(f"no file {id} is being written");
        }
        if offset != k.size or len(piece) == 0 {
            return k.size;
        }
        run(db, "insert into sf_pieces (id, at, data) values (?, ?, ?)", (id, offset, piece));
        size = offset + len(piece);
        run(db, "update sf_files set size = ? where id = ?", (size, id));
        return size;
    }

    return int(self.file().write(add));
}

impl SharedFiles.finish(id: str) -> Kept {
    def close_file(db: any) -> any {
        k = known(db, id);
        if k is None {
            raise LookupError(f"no file {id}");
        }
        if not k.whole {
            run(db, "update sf_files set whole = 1 where id = ?", (id,));
            k.whole = True;
        }
        return k;
    }

    done: Kept = self.file().write(close_file);
    return done;
}

impl SharedFiles.stat(id: str) -> Kept | None {
    found: Kept | None = self.file().read(lambda (db: any) -> any { known(db, id) });
    return found;
}

impl SharedFiles.read(id: str, start: int, most: int) -> bytes {
    def take(db: any) -> any {
        k = known(db, id);
        if k is None or not k.whole {
            raise LookupError(f"no file {id}");
        }
        if start < 0 or start >= k.size or most <= 0 {
            return b"";
        }
        end = min(k.size, start + most);
        parts: list[bytes] = [];
        for r in rows_of(
            db,
            "select at, data from sf_pieces where id = ? and at < ? and at + length(data) > ? "
            "order by at",
            (id, end, start),
        ) {
            at = int(r[0]);
            data = bytes(r[1]);
            parts.append(data[max(0, start - at):min(len(data), end - at)]);
        }
        return b"".join(parts);
    }

    got: bytes = self.file().read(take);
    return got;
}

impl SharedFiles.drop(ids: list[str]) {
    def remove(db: any) -> any {
        for id in ids {
            run(db, "delete from sf_pieces where id = ?", (id,));
            run(db, "delete from sf_files where id = ?", (id,));
        }
        return None;
    }

    self.file().write(remove);
}

impl SharedFiles.every -> Iterator[Kept] {
    def all_files(db: any) -> any {
        return [kept_of(r) for r in rows_of(db, f"select {COLUMNS} from sf_files order by made")];
    }

    found: list[Kept] = self.file().read(all_files);
    for k in found {
        yield k;
    }
}
