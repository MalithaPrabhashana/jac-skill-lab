"""One SQLite file that every process of an app on one machine opens at once, and the tables kept in it."""

import os;
import random;
import sqlite3;
import threading;
import time;
import from common.contract { DataError }

glob LAYOUT: int = 1;

glob TABLES: list[str] = [
    "CREATE TABLE IF NOT EXISTS limit_uses (scope TEXT NOT NULL, actor TEXT NOT NULL, at REAL NOT "
    "NULL, until REAL NOT NULL)",
    "CREATE INDEX IF NOT EXISTS limit_uses_key ON limit_uses (scope, actor, at)",
    "CREATE INDEX IF NOT EXISTS limit_uses_until ON limit_uses (until)",
    "CREATE TABLE IF NOT EXISTS files (id TEXT PRIMARY KEY, ctype TEXT NOT NULL, size INTEGER NOT "
    "NULL, made REAL NOT NULL, whole INTEGER NOT NULL)",
    "CREATE TABLE IF NOT EXISTS file_pieces (id TEXT NOT NULL, at INTEGER NOT NULL, data BLOB NOT "
    "NULL, PRIMARY KEY (id, at))",
];

obj SharedDb {
    has path: str,
        busy_seconds: float = 10.0,
        conn: sqlite3.Connection | None postinit,
        turn: any postinit,
        depth: int postinit,
        kind: str postinit;

    def postinit;
    def connection -> sqlite3.Connection;
    def open_file;
    def retried(statement: str, args: list[any] = []) -> any;
    def enter(kind: str);
    def leave(failed: bool);
    def __enter__ -> SharedDb;
    def __exit__(exc_type: any, exc: any, tb: any) -> bool;
    def rows(sql: str, args: list[any] = []) -> list[any];
    def one(sql: str, args: list[any] = []) -> any;
    def run(sql: str, args: list[any] = []) -> int;
    def snapshot -> Snapshot;
    def close;
}

obj Snapshot {
    has db: SharedDb;

    def __enter__ -> SharedDb;
    def __exit__(exc_type: any, exc: any, tb: any) -> bool;
}

def kept_at(path: str, data_dir: str) -> str;
def open_shared(path: str, data_dir: str, busy_seconds: float = 10.0) -> SharedDb;
