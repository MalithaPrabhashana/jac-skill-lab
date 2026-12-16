"""Focusdesk's rules: tasks, the focus and break timer, and the sessions it records, as plain data.

Every function here takes the moment it runs at (`now`, seconds since the epoch), so the rules are
tested without a clock. The server keeps one `Data` and saves it after each change."""

obj Task {
    has id: str,
        name: str;
}

obj Session {
    has id: str,
        task_id: str,
        task_name: str,
        start: float,
        seconds: int,
        completed: bool;
}

obj Settings {
    has focus_minutes: int,
        break_minutes: int,
        sound: bool;
}

obj Timer {
    has phase: str,
        task_id: str,
        task_name: str,
        started: float,
        ends_at: float,
        remaining: float,
        paused: bool,
        planned: int,
        alert: str,
        alert_id: int;
}

obj Snapshot {
    has tasks: list[Task],
        settings: Settings,
        timer: Timer,
        now: float;
}

obj SessionRow {
    has task_name: str,
        start_label: str,
        seconds: int,
        completed: bool;
}

obj TaskTotal {
    has task_name: str,
        total: int,
        per_day: list[int];
}

obj History {
    has today: list[SessionRow],
        today_total: int,
        days: list[str],
        totals: list[TaskTotal],
        day_totals: list[int],
        week_total: int;
}

obj Data {
    has tasks: list[Task] = [],
        sessions: list[Session] = [],
        settings: Settings = default_settings(),
        timer: Timer = idle_timer(),
        next_id: int = 1;
}

def default_settings -> Settings;

def idle_timer -> Timer;

def new_id(d: Data, prefix: str) -> str;

def find_task(d: Data, task_id: str) -> Task | None;

def clean_name(name: str) -> str;

def add_task(d: Data, name: str) -> bool;

def rename_task(d: Data, task_id: str, name: str) -> bool;

def remove_task(d: Data, task_id: str, now: float) -> bool;

def start_focus(d: Data, task_id: str, now: float) -> bool;

def left(t: Timer, now: float) -> float;

def pause(d: Data, now: float) -> bool;

def resume(d: Data, now: float) -> bool;

def stop(d: Data, now: float) -> bool;

def raise_alert(d: Data, what: str);

def record(d: Data, seconds: int, completed: bool);

def advance(d: Data, now: float) -> bool;

def snapshot_of(d: Data, now: float) -> Snapshot;
