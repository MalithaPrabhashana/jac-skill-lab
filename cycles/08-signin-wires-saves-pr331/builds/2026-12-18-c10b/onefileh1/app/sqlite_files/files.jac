"""The `files` plugin that keeps each file's bytes, in pieces, in the one SQLite file every instance of an app opens.

A file begun and not finished has no whole flag, so it is never read or listed as whole.
"""

import threading;
import time;
import from common.contract { Host }
import from files.contract { Files, Kept }
import from shared_db { open_shared, shared_path }

glob PIECE: int = 4194304;

def kept_of(r: any) -> Kept;

obj SqliteFiles(Files) {
    has path: str = "";

    has db: any postinit,
        data_dir: str postinit,
        file: str postinit,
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
