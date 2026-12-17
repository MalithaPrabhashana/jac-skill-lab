impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), size=int(r[1]), ctype=str(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl SqliteFiles.postinit {
    self.db = None;
    self.data_dir = "";
    self.turn = threading.Lock();
}

impl SqliteFiles.kept_as -> str {
    return self.path if self.path != "" else os.path.join(self.data_dir, "shared.db");
}

impl SqliteFiles.open(host: dyn Host) {
    self.data_dir = host.data_dir();
    self.db = open_shared(self.kept_as(), FILE_TABLES);
}

impl SqliteFiles.known(id: str) -> Kept | None {
    for r in self.db.execute(f"select {KEPT_COLUMNS} from files_kept where id = ?", (id,)) {
        return kept_of(r);
    }
    return None;
}

impl SqliteFiles.piece -> int {
    return PIECE;
}

impl SqliteFiles.begin(id: str, ctype: str) {
    with self.turn {
        write_begin(self.db);
        try {
            if self.known(id) is not None {
                raise ValueError(f"the file {id} is kept already");
            }
            self.db.execute(
                "insert into files_kept (id, ctype, size, made, whole) values (?, ?, 0, ?, 0)",
                (id, ctype, time.time()),
            );
            write_end(self.db);
        } except Exception as e {
            write_cancel(self.db);
            raise e;
        }
    }
}

impl SqliteFiles.append(id: str, offset: int, piece: bytes) -> int {
    with self.turn {
        write_begin(self.db);
        try {
            k = self.known(id);
            if k is None or k.whole {
                raise LookupError(f"no file {id} is being written");
            }
            if len(piece) > PIECE {
                raise ValueError(
                    f"a piece of {len(piece)} bytes is more than the {PIECE} it takes"
                );
            }
            if offset != k.size or len(piece) == 0 {
                write_end(self.db);
                return k.size;
            }
            self.db.execute(
                "insert into files_parts (id, offset, data) values (?, ?, ?)", (id, offset, piece)
            );
            size = offset + len(piece);
            self.db.execute("update files_kept set size = ? where id = ?", (size, id));
            write_end(self.db);
            return size;
        } except Exception as e {
            write_cancel(self.db);
            raise e;
        }
    }
}

impl SqliteFiles.finish(id: str) -> Kept {
    with self.turn {
        write_begin(self.db);
        try {
            k = self.known(id);
            if k is None {
                raise LookupError(f"no file {id}");
            }
            if not k.whole {
                self.db.execute("update files_kept set whole = 1 where id = ?", (id,));
                k.whole = True;
            }
            write_end(self.db);
            return k;
        } except Exception as e {
            write_cancel(self.db);
            raise e;
        }
    }
}

impl SqliteFiles.stat(id: str) -> Kept | None {
    with self.turn {
        return self.known(id);
    }
}

impl SqliteFiles.read(id: str, start: int, most: int) -> bytes {
    with self.turn {
        k = self.known(id);
        if k is None or not k.whole {
            raise LookupError(f"no file {id}");
        }
        if start >= k.size or most <= 0 {
            return b"";
        }
        end = min(start + most, k.size);
        parts: list[bytes] = [];
        for r in self.db.execute(
            "select offset, data from files_parts where id = ? and offset < ? and offset + "
            "length(data) > ? order by offset",
            (id, end, start),
        ) {
            at = int(r[0]);
            data: bytes = r[1];
            lo = max(start, at) - at;
            hi = min(end, at + len(data)) - at;
            parts.append(data[lo:hi]);
        }
        return b"".join(parts);
    }
}

impl SqliteFiles.drop(ids: list[str]) {
    with self.turn {
        write_begin(self.db);
        try {
            for id in ids {
                self.db.execute("delete from files_parts where id = ?", (id,));
                self.db.execute("delete from files_kept where id = ?", (id,));
            }
            write_end(self.db);
        } except Exception as e {
            write_cancel(self.db);
            raise e;
        }
    }
}

impl SqliteFiles.every -> Iterator[Kept] {
    all: list[Kept] = [];
    with self.turn {
        for r in self.db.execute(f"select {KEPT_COLUMNS} from files_kept order by made") {
            all.append(kept_of(r));
        }
    }
    for k in all {
        yield k;
    }
}
