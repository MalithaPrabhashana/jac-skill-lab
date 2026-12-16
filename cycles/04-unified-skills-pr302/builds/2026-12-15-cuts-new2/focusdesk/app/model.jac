"""What the timer's server and its pages send each other: tasks, settings, the timer, sessions and history."""

obj TaskView {
    has id: str,
        name: str,
        focused_today: int = 0;
}

obj SettingsView {
    has focus_minutes: int = 25,
        break_minutes: int = 5,
        sound: bool = True;
}

obj TimerView {
    has phase: str = "idle",
        task_id: str = "",
        task_name: str = "",
        started_at: float = 0.0,
        length: int = 0,
        elapsed: float = 0.0,
        running: bool = False;
}

obj Snapshot {
    has tasks: list[TaskView] = [],
        settings: SettingsView = SettingsView(),
        timer: TimerView = TimerView(),
        events: list[str] = [],
        now: float = 0.0;
}

obj SessionView {
    has task_name: str,
        started_at: float,
        length: int,
        completed: bool = True;
}

obj TaskTotal {
    has task_name: str,
        seconds: int,
        days: list[int] = [];
}

obj HistoryView {
    has today: list[SessionView] = [],
        today_total: int = 0,
        week: list[TaskTotal] = [],
        week_total: int = 0,
        day_starts: list[float] = [];
}
