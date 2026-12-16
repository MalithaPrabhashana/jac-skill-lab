"""`files` kept in a SQLite file every process of a machine opens: each file's record, and its bytes in pieces."""

import time;
import from common.contract { Host }
import from files.contract { Files, Kept }
import from shared_sqlite { SharedFile, file_path, open_shared }

glob FILE_TABLES: list[str] = [
    "create table if not exists file_records (id text primary key, ctype text not null, size "
    "integer not null, made real not null, whole integer not null)",
    "create table if not exists file_pieces (id text not null, at integer not null, data blob not "
    "null, primary key (id, at))",
];

glob MOST_PIECE: int = 16777216;

glob RECORD: str = "select id, size, ctype, made, whole from file_records";

def kept_of(r: any) -> Kept;
def known(db: any, id: str) -> Kept | None;

obj SqliteFiles(Files) {
    has path: str = "",
        wait_ms: int = 30000,
        piece_size: int = 1048576;

    has file: SharedFile | None postinit;

    def postinit;
    def opened -> SharedFile;
    def open(host: dyn Host);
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
