"""One SQLite file that the processes of a machine open at once: where it is, its tables, and writes taken in turn.

Plugins of any abstraction declare this library; it imports only `common.contract`.
"""

import os;
import sqlite3;
import threading;
import time;
import from common.contract { DataError, Host }

glob DEFAULT_FILE: str = "shared.db";

def file_path(setting: str, host: dyn Host) -> str;
def busy(e: Exception) -> bool;

obj SharedFile {
    has path: str,
        wait_ms: int = 30000;

    has db: any postinit,
        turn: any postinit;

    def postinit;
    def open(tables: list[str]);
    def connected(tables: list[str]) -> any;
    def transact(start: str, work: Callable[[any], any]) -> any;
    def rows(sql: str, params: list[any] = []) -> list[any];
    def reading(work: Callable[[any], any]) -> any;
    def write(work: Callable[[any], any]) -> any;
    def close;
}

def open_shared(path: str, tables: list[str], wait_ms: int = 30000) -> SharedFile;
