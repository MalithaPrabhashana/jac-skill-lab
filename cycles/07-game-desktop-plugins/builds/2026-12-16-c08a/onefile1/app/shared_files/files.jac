"""`files` kept in a SQLite file that every process of the app on one machine shares: each piece of a file a row."""

import time;
import from common.contract { DataError, Host }
import from files.contract { Files, Kept }
import from shared_sqlite.db { SharedDb, open_shared }

glob MOST_PIECE: int = 16777216;

glob COLUMNS: str = "id, size, ctype, made, whole";

def kept_of(r: any) -> Kept;

obj SharedFiles(Files) {
    has path: str = "shared.db",
        busy_seconds: float = 10.0,
        piece_bytes: int = 1048576;

    has db: SharedDb | None postinit;

    def postinit;

    def open(host: dyn Host);

    def kept -> SharedDb;

    def kept_as -> str;

    def piece -> int;

    def known(id: str) -> Kept | None;

    def begin(id: str, ctype: str);

    def append(id: str, offset: int, piece: bytes) -> int;

    def finish(id: str) -> Kept;

    def stat(id: str) -> Kept | None;

    def read(id: str, start: int, most: int) -> bytes;

    def drop(ids: list[str]);

    def every -> Iterator[Kept];
}
