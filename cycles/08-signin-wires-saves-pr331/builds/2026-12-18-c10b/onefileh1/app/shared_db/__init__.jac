"""The one SQLite file the shared limits and files plugins keep together.

It makes the tables they need when they are missing, and opens the connection each instance of an app takes to that file.
"""

import os;
import sqlite3;
import time;

glob SHARED_TABLES: list[str] = [
    "create table if not exists kept_files (id text primary key, ctype text not null, size integer "
    "not null, made real not null, whole integer not null)",
    "create table if not exists kept_pieces (id text not null, pos integer not null, bytes blob "
    "not null, primary key (id, pos))",
    "create table if not exists limit_uses (scope text not null, actor text not null, used real "
    "not null, seconds integer not null)",
    "create index if not exists limit_uses_by_key on limit_uses (scope, actor, used)",
];

def shared_path(path: str, data_dir: str) -> str;
def open_shared(path: str) -> any;
