"""One SQLite file that every process on a machine opens at once.

Its tables are made by whichever process gets there first, and each write is taken whole.
"""

import os;
import sqlite3;

def open_shared(path: str, tables: list[str]) -> any;

def write_begin(db: any);

def write_end(db: any);

def write_cancel(db: any);
