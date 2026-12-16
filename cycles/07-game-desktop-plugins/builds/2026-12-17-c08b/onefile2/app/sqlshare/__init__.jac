"""One SQLite file shared by plugins and by every process on a machine: each part's tables made once, writes serialised.

Each plugin that keeps data in the file is a part, with tables of its own and a layout version
recorded in `sqlshare_parts`. The file is in WAL mode, and `write` runs its work in a `BEGIN
IMMEDIATE` transaction, so a read-check-write is atomic across processes. SQLite's own busy
timeout is 0: a thread waiting in it keeps the runtime's lock, so no other thread of the program,
the one holding the file among them, could run. A transaction that meets a busy file is rolled
back, and run again after a sleep that lets other threads run, until `busy_ms` passes.

Work reads and writes through `rows_of`, `first_of` and `run`, which read every row and close the
statement at once, so no statement left open holds a read snapshot past `commit`.
"""

import os;
import random;
import sqlite3;
import threading;
import time;
import from common.contract { DataError, Host }

glob FILE_NAME: str = "sqlshare.db";

glob PARTS_TABLE: str = "create table if not exists sqlshare_parts (part text primary key, version "
    "integer not null)";

def is_busy(e: Exception) -> bool;
def rows_of(db: any, sql: str, args: tuple[any, ...] = ()) -> list[any];
def first_of(db: any, sql: str, args: tuple[any, ...] = ()) -> any;
def run(db: any, sql: str, args: tuple[any, ...] = ()) -> int;
def kept_at(path: str, host: dyn Host) -> str;

obj Shared {
    has path: str,
        busy_ms: int = 30000;

    has db: any postinit,
        turn: any postinit;

    def postinit;
    def connect;
    def open_part(part: str, version: int, tables: list[str]);
    def once(begin: str, work: Callable[[any], any]) -> any;
    def retrying(attempt: Callable[[], any]) -> any;
    def write(work: Callable[[any], any]) -> any;
    def read(work: Callable[[any], any]) -> any;
    def parts -> dict[str, int];
    def close;
}

def open_shared(
    path: str, part: str, version: int, tables: list[str], busy_ms: int = 30000
) -> Shared;
