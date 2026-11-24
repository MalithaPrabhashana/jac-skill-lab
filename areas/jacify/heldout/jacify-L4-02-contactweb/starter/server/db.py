"""SQLite connection and schema."""

import os
import sqlite3
import threading

DB_PATH = os.environ.get("CONTACTS_DB", "contacts.db")

_lock = threading.Lock()
_conn = sqlite3.connect(DB_PATH, check_same_thread=False)
_conn.row_factory = sqlite3.Row
_conn.execute("PRAGMA foreign_keys = ON")

_conn.executescript(
    """
    CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL,
        salt TEXT NOT NULL
    );
    CREATE TABLE IF NOT EXISTS sessions (
        token TEXT PRIMARY KEY,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE
    );
    CREATE TABLE IF NOT EXISTS people (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
        name TEXT NOT NULL,
        about TEXT NOT NULL
    );
    -- One row per connection, stored with low_id < high_id so a pair is never stored twice.
    CREATE TABLE IF NOT EXISTS connections (
        low_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
        high_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
        PRIMARY KEY (low_id, high_id)
    );
    """
)


def query(sql, params=()):
    with _lock:
        return _conn.execute(sql, params).fetchall()


def execute(sql, params=()):
    with _lock:
        cur = _conn.execute(sql, params)
        _conn.commit()
        return cur.lastrowid, cur.rowcount
