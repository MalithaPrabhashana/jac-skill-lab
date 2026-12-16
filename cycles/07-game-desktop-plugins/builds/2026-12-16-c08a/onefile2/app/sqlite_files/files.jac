"""Files kept in a SQLite file every process on the machine shares: what is known of each, and its bytes as pieces.

A file is a row of `file_meta`, begun with `whole = 0`, and a row of `file_pieces` for each
piece as it arrives. A piece is written in the same write as the size it brings the file to, so
two instances never write one piece twice, and a file is whole only once `finish` says so.
"""

import time;
import from common.contract { Host }
import from files.contract { Files, Kept }
import from shared_db.db { SharedDb, open_shared, shared_path }

glob FILES_SCHEMA: list[str] = [
    "CREATE TABLE IF NOT EXISTS file_meta (id TEXT PRIMARY KEY, ctype TEXT NOT NULL, size INTEGER "
    "NOT NULL, made REAL NOT NULL, whole INTEGER NOT NULL)",
    "CREATE TABLE IF NOT EXISTS file_pieces (id TEXT NOT NULL, offset INTEGER NOT NULL, len "
    "INTEGER NOT NULL, data BLOB NOT NULL, PRIMARY KEY (id, offset))",
];

glob META_COLUMNS: str = "id, size, ctype, made, whole";

def kept_of(r: any) -> Kept;

obj SqliteFiles(Files) {
    has path: str = "shared.db",
        busy_ms: int = 10000,
        piece_bytes: int = 1048576,
        db: SharedDb | None postinit,
        where: str postinit;

    def postinit;

    def open(host: dyn Host);

    def kept -> SharedDb;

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
