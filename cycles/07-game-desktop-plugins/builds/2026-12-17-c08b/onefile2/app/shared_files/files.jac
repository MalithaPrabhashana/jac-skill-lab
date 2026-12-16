"""`files` kept in a SQLite file every process on the machine opens: each file's record, and its bytes as pieces."""

import time;
import from common.contract { Host }
import from files.contract { Files, Kept }
import from sqlshare { Shared, first_of, kept_at, open_shared, rows_of, run }

glob PART: str = "shared_files";

glob LAYOUT: int = 1;

glob TABLES: list[str] = [
    "create table sf_files (id text primary key, type text not null, size integer not null, made "
    "real not null, whole integer not null)",
    "create table sf_pieces (id text not null, at integer not null, data blob not null, primary "
    "key (id, at))",
];

glob COLUMNS: str = "id, size, type, made, whole";

glob MOST_PIECE: int = 16777216;

def kept_of(r: any) -> Kept;
def known(db: any, id: str) -> Kept | None;

obj SharedFiles(Files) {
    has path: str = "",
        busy_ms: int = 30000,
        piece_bytes: int = 1048576;

    has kept: Shared | None postinit,
        where: str postinit;

    def postinit;
    def open(host: dyn Host);
    def file -> Shared;
    def kept_as -> str;
    def piece -> int;
    def begin(id: str, ctype: str);
    def append(id: str, offset: int, piece: bytes) -> int;
    def finish(id: str) -> Kept;
    def stat(id: str) -> Kept | None;
    def read(id: str, start: int, most: int) -> bytes;
    def drop(ids: list[str]);
    def every -> Iterator[Kept];
}
