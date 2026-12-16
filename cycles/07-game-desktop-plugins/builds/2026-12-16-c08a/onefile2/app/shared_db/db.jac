"""One SQLite file that the processes of one machine share: opened in WAL mode, its tables made, each write taken whole.

`open_shared` gives a `SharedDb`. Reads go through `rows`; a write that must be whole goes in
`with db.writing() as c { ... }`, which holds the file's write lock (BEGIN IMMEDIATE) from its
first statement to its commit, so two processes never interleave their read-then-write.
"""

import os;
import sqlite3;
import threading;
import time;
import from common.contract { DataError }

obj SharedDb {
    has path: str,
        schema: list[str] = [],
        busy_ms: int = 10000,
        conn: sqlite3.Connection | None postinit,
        lock: threading.Lock postinit;

    def postinit;

    def open -> SharedDb;

    def connect_once -> sqlite3.Connection;

    def connection -> sqlite3.Connection;

    def rows(sql: str, params: list[any] = []) -> list[any];

    def writing -> Writing;

    def close;
}

obj Writing {
    has db: SharedDb;

    def __enter__ -> sqlite3.Connection;

    def __exit__(exc_type: any, exc: any, tb: any) -> bool;
}

def transient(e: sqlite3.OperationalError) -> bool;

def retried(step: Callable[[], any], busy_ms: int) -> any;

def shared_path(path: str, data_dir: str) -> str;

def open_shared(path: str, schema: list[str], busy_ms: int = 10000) -> SharedDb;
