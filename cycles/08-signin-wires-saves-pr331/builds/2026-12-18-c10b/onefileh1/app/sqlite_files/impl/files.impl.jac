impl kept_of(r: any) -> Kept {
    return Kept(
        id=str(r[0]), ctype=str(r[1]), size=int(r[2]), made=float(r[3]), whole=int(r[4]) != 0
    );
}

impl SqliteFiles.postinit {
    self.db = None;
    self.data_dir = "";
    self.file = "";
    self.turn = threading.Lock();
}

impl SqliteFiles.kept_as -> str {
    return self.file;
}

impl SqliteFiles.open(host: dyn Host) {
    self.data_dir = host.data_dir();
    self.file = shared_path(self.path, self.data_dir);
    self.db = open_shared(self.file);
}

impl SqliteFiles.known(id: str) -> Kept | None {
    for r in self.db.execute(
        "select id, ctype, size, made, whole from kept_files where id = ?", (id,)
    ) {
        return kept_of(r);
    }
    return None;
}

impl SqliteFiles.piece -> int {
    return PIECE;
}

impl SqliteFiles.begin(id: str, ctype: str) {
    with self.turn {
        self.db.execute("begin immediate");
        try {
            if self.known(id) is not None {
                raise ValueError(f"the file {id} is kept already");
            }
            self.db.execute(
                "insert into kept_files (id, ctype, size, made, whole) values (?, ?, 0, ?, 0)",
                (id, ctype, time.time()),
            );
            self.db.execute("commit");
        } except Exception as e {
            self.db.execute("rollback");
            raise e;
        }
    }
}

impl SqliteFiles.append(id: str, offset: int, piece: bytes) -> int {
    with self.turn {
        self.db.execute("begin immediate");
        try {
            k = self.known(id);
            if k is None or k.whole {
                raise LookupError(f"no file {id} is being written");
            }
            if offset != k.size or len(piece) == 0 {
                self.db.execute("commit");
                return k.size;
            }
            self.db.execute(
                "insert into kept_pieces (id, pos, bytes) values (?, ?, ?)", (id, offset, piece)
            );
            size = offset + len(piece);
            self.db.execute("update kept_files set size = ? where id = ?", (size, id));
            self.db.execute("commit");
            return size;
        } except Exception as e {
            self.db.execute("rollback");
            raise e;
        }
    }
}

impl SqliteFiles.finish(id: str) -> Kept {
    with self.turn {
        self.db.execute("begin immediate");
        try {
            k = self.known(id);
            if k is None {
                raise LookupError(f"no file {id}");
            }
            if k.whole {
                self.db.execute("commit");
                return k;
            }
            self.db.execute("update kept_files set whole = 1 where id = ?", (id,));
            self.db.execute("commit");
            k.whole = True;
            return k;
        } except Exception as e {
            self.db.execute("rollback");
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
        stop = start + min(most, k.size - start);
        parts: list[bytes] = [];
        for r in self.db.execute(
            "select pos, bytes from kept_pieces where id = ? and pos < ? and pos + length(bytes) > "
            "? order by pos",
            (id, stop, start),
        ) {
            pos = int(r[0]);
            data: bytes = r[1];
            lo = max(start, pos);
            hi = min(stop, pos + len(data));
            parts.append(data[lo - pos:hi - pos]);
        }
        return b"".join(parts);
    }
}

impl SqliteFiles.drop(ids: list[str]) {
    with self.turn {
        for id in ids {
            self.db.execute("begin immediate");
            try {
                self.db.execute("delete from kept_pieces where id = ?", (id,));
                self.db.execute("delete from kept_files where id = ?", (id,));
                self.db.execute("commit");
            } except Exception as e {
                self.db.execute("rollback");
                raise e;
            }
        }
    }
}

impl SqliteFiles.every -> Iterator[Kept] {
    all: list[Kept] = [];
    with self.turn {
        for r in self.db.execute(
            "select id, ctype, size, made, whole from kept_files order by made"
        ) {
            all.append(kept_of(r));
        }
    }
    for k in all {
        yield k;
    }
}
