"""The `files` abstraction with each file's bytes kept in one SQLite file that every process on the machine shares.

A file is begun, given its pieces as they arrive, and finished. Until it is finished it is not whole: it is listed with whole false, and it cannot be read. Every piece is a row keyed by its offset, so a file's bytes are never held whole in memory.
"""

import os;
import threading;
import time;
import from common.contract { Host }
import from files.contract { Files, Kept }
import from sqlshare.db { open_shared, write_begin, write_end, write_cancel }

glob PIECE: int = 4194304;

glob FILE_TABLES: list[str] = [
    "create table if not exists files_kept (id text primary key, ctype text not null, size integer "
    "not null, made real not null, whole integer not null)",
    "create table if not exists files_parts (id text not null, offset integer not null, data blob "
    "not null, primary key (id, offset))",
];

glob KEPT_COLUMNS: str = "id, size, ctype, made, whole";

def kept_of(r: any) -> Kept;

obj SqliteFiles(Files) {
    has path: str = "";

    has db: any postinit,
        data_dir: str postinit,
        turn: any postinit;

    def postinit;

    def kept_as -> str;

    def open(host: dyn Host);

    def known(id: str) -> Kept | None;

    def piece -> int;

    def begin(id: str, ctype: str);

    def append(id: str, offset: int, piece: bytes) -> int;

    def finish(id: str) -> Kept;

    def stat(id: str) -> Kept | None;

    def read(id: str, start: int, most: int) -> bytes;

    def drop(ids: list[str]);

    def every -> Iterator[Kept];
}
