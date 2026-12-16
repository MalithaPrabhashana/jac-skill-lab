"""Focusdesk's server: the endpoints the window calls, and the file every change is saved to at once.

The data is one JSON file, `focusdesk.json`, in the user's application data directory
(`~/Library/Application Support/Focusdesk` on macOS), or in `FOCUSDESK_DATA_DIR` where it is set."""

import json;
import os;
import sys;
import threading;
import time;
import from datetime { date, datetime, timedelta }
import from stdjac { decode, encode }

glob lock = threading.Lock();

glob held: list[Data] = [];

def data_dir -> str;

def data_file -> str;

def load -> Data;

def save(d: Data);

def current -> Data;

def task_label(d: Data, s: Session) -> str;

def history_of(d: Data, now: float) -> History;

def change(does: Callable[[Data, float], bool]) -> Snapshot;

def:pub snapshot -> Snapshot;

def:pub new_task(name: str) -> Snapshot;

def:pub change_task_name(task_id: str, name: str) -> Snapshot;

def:pub delete_task(task_id: str) -> Snapshot;

def:pub begin(task_id: str) -> Snapshot;

def:pub hold -> Snapshot;

def:pub carry_on -> Snapshot;

def:pub finish -> Snapshot;

def:pub dismiss -> Snapshot;

def:pub change_settings(focus_minutes: int, break_minutes: int, sound: bool) -> Snapshot;

def:pub get_history -> History;
