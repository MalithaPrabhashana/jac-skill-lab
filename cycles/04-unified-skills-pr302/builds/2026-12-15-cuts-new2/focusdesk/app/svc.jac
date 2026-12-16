"""The focus timer's server: tasks, settings, the running timer and the sessions it logs, kept under the shared root."""

import os;
import sys;
import threading;
import time;
import from stdjac { jobj }

node Settings {
    has focus_minutes: int = 25,
        break_minutes: int = 5,
        sound: bool = True;
}

node Task {
    has name: str,
        created: float = 0.0,
        removed: bool = False;
}

node Session {
    has started_at: float,
        length: int,
        completed: bool = True;
}

node Timer {
    has phase: str = "idle",
        started_at: float = 0.0,
        length: int = 0,
        elapsed_before: float = 0.0,
        resumed_at: float = 0.0;
}

edge Logged: Task --> Session {}

edge Runs: Timer --> Task {}

glob lock: threading.Lock = threading.Lock();

def user_data_dir -> str;

with entry {
    if "JAC_FOCUSDESK_DATA" not in os.environ {
        os.environ["JAC_FOCUSDESK_DATA"] = user_data_dir();
    }
}

def settings_node -> Settings;

def timer_node -> Timer;

def live_tasks -> list[Task];

def find_task(id: str) -> Task | None;

def timer_task(t: Timer) -> Task | None;

def elapsed_of(t: Timer, now: float) -> float;

def log_session(task: Task | None, started_at: float, length: int, completed: bool);

def clear_timer(t: Timer);

def begin_phase(t: Timer, phase: str, length: int, at: float);

def settle(now: float) -> list[str];

def seconds_since(task: Task, since: float) -> int;

def snapshot_now(day_start: float, events: list[str]) -> Snapshot;

def:pub snapshot(day_start: float) -> Snapshot;

def:pub add_task(name: str) -> str;

def:pub rename_task(id: str, name: str) -> str;

def:pub remove_task(id: str) -> str;

def:pub start_focus(task_id: str) -> str;

def:pub pause -> str;

def:pub resume -> str;

def:pub stop -> str;

def:pub save_settings(focus_minutes: int, break_minutes: int, sound: bool) -> str;

def:pub history(day_starts: list[float]) -> HistoryView;
