impl settings_node -> Settings {
    found = [root.shared --> [?:Settings]];
    if found {
        return found[0];
    }
    return root.shared ++> Settings();
}

impl timer_node -> Timer {
    found = [root.shared --> [?:Timer]];
    if found {
        return found[0];
    }
    return root.shared ++> Timer();
}

impl live_tasks -> list[Task] {
    return [root.shared --> [?:Task, removed == False]];
}

impl find_task(id: str) -> Task | None {
    n = jobj(id);
    if isinstance(n, Task) and not n.removed {
        return n;
    }
    return None;
}

impl timer_task(t: Timer) -> Task | None {
    found = [t ->:Runs:-> [?:Task]];
    if found {
        return found[0];
    }
    return None;
}

impl elapsed_of(t: Timer, now: float) -> float {
    if t.resumed_at > 0.0 {
        return t.elapsed_before + max(0.0, now - t.resumed_at);
    }
    return t.elapsed_before;
}

impl log_session(task: Task | None, started_at: float, length: int, completed: bool) {
    if task is not None and length > 0 {
        task +>:Logged:+> Session(started_at=started_at, length=length, completed=completed);
    }
}

impl clear_timer(t: Timer) {
    task = timer_task(t);
    if task is not None {
        t del ->:Runs:-> task;
    }
    t.phase = "idle";
    t.started_at = 0.0;
    t.length = 0;
    t.elapsed_before = 0.0;
    t.resumed_at = 0.0;
}

impl begin_phase(t: Timer, phase: str, length: int, at: float) {
    t.phase = phase;
    t.started_at = at;
    t.length = length;
    t.elapsed_before = 0.0;
    t.resumed_at = at;
}

impl settle(now: float) -> list[str] {
    t = timer_node();
    events: list[str] = [];
    if t.phase == "focus" and t.resumed_at > 0.0 and elapsed_of(t, now) >= float(t.length) {
        ended_at = t.resumed_at + (float(t.length) - t.elapsed_before);
        log_session(timer_task(t), t.started_at, t.length, True);
        if now - ended_at < 120.0 {
            events.append("focus_done");
        }
        s = settings_node();
        begin_phase(t, "break", s.break_minutes * 60, ended_at);
    }
    if t.phase == "break" and t.resumed_at > 0.0 and elapsed_of(t, now) >= float(t.length) {
        ended_at = t.resumed_at + (float(t.length) - t.elapsed_before);
        if now - ended_at < 120.0 {
            events.append("break_done");
        }
        clear_timer(t);
    }
    return events;
}

impl seconds_since(task: Task, since: float) -> int {
    return sum([s.length for s in [task ->:Logged:-> [?:Session, started_at >= since]]]);
}

impl snapshot_now(day_start: float, events: list[str]) -> Snapshot {
    now = time.time();
    t = timer_node();
    s = settings_node();
    task = timer_task(t);
    tasks = sorted(live_tasks(), key=lambda (x: Task) -> float { x.created });
    return Snapshot(
        tasks=[
            TaskView(id=jid(x), name=x.name, focused_today=seconds_since(x, day_start))
            for x in tasks
        ],
        settings=SettingsView(
            focus_minutes=s.focus_minutes, break_minutes=s.break_minutes, sound=s.sound
        ),
        timer=TimerView(
            phase=t.phase,
            task_id=jid(task) if task is not None else "",
            task_name=task.name if task is not None else "",
            started_at=t.started_at,
            length=t.length,
            elapsed=elapsed_of(t, now),
            running=t.resumed_at > 0.0,
        ),
        events=events,
        now=now,
    );
}

impl snapshot(day_start: float) -> Snapshot {
    with lock {
        events = settle(time.time());
        return snapshot_now(day_start, events);
    }
}

impl add_task(name: str) -> str {
    clean = name.strip();
    if clean == "" {
        return "A task needs a name.";
    }
    if len(clean) > 80 {
        return "Keep the name under 80 characters.";
    }
    with lock {
        root.shared ++> Task(name=clean, created=time.time());
    }
    return "";
}

impl rename_task(id: str, name: str) -> str {
    clean = name.strip();
    if clean == "" {
        return "A task needs a name.";
    }
    if len(clean) > 80 {
        return "Keep the name under 80 characters.";
    }
    with lock {
        task = find_task(id);
        if task is None {
            return "That task is gone.";
        }
        task.name = clean;
    }
    return "";
}

impl remove_task(id: str) -> str {
    with lock {
        task = find_task(id);
        if task is None {
            return "That task is gone.";
        }
        t = timer_node();
        running = timer_task(t);
        if running is not None and jid(running) == id {
            settle(time.time());
            if t.phase == "focus" {
                return "Stop the session on this task first.";
            }
            if t.phase == "break" {
                clear_timer(t);
            }
        }
        task.removed = True;
    }
    return "";
}

impl start_focus(task_id: str) -> str {
    with lock {
        now = time.time();
        settle(now);
        task = find_task(task_id);
        if task is None {
            return "Pick a task first.";
        }
        t = timer_node();
        if t.phase == "focus" {
            return "A focus session is already running.";
        }
        clear_timer(t);
        begin_phase(t, "focus", settings_node().focus_minutes * 60, now);
        t +>:Runs:+> task;
    }
    return "";
}

impl pause -> str {
    with lock {
        now = time.time();
        settle(now);
        t = timer_node();
        if t.phase == "idle" or t.resumed_at == 0.0 {
            return "Nothing is running.";
        }
        t.elapsed_before = elapsed_of(t, now);
        t.resumed_at = 0.0;
    }
    return "";
}

impl resume -> str {
    with lock {
        now = time.time();
        settle(now);
        t = timer_node();
        if t.phase == "idle" or t.resumed_at > 0.0 {
            return "Nothing is paused.";
        }
        t.resumed_at = now;
    }
    return "";
}

impl stop -> str {
    with lock {
        now = time.time();
        settle(now);
        t = timer_node();
        if t.phase == "focus" {
            done = int(elapsed_of(t, now));
            if done >= 60 {
                log_session(timer_task(t), t.started_at, done, False);
            }
        }
        clear_timer(t);
    }
    return "";
}

impl save_settings(focus_minutes: int, break_minutes: int, sound: bool) -> str {
    if focus_minutes < 1 or focus_minutes > 180 {
        return "Focus length is 1 to 180 minutes.";
    }
    if break_minutes < 1 or break_minutes > 60 {
        return "Break length is 1 to 60 minutes.";
    }
    with lock {
        s = settings_node();
        s.focus_minutes = focus_minutes;
        s.break_minutes = break_minutes;
        s.sound = sound;
    }
    return "";
}

impl history(day_starts: list[float]) -> HistoryView {
    with lock {
        settle(time.time());
        if len(day_starts) == 0 {
            return HistoryView();
        }
        today_start = day_starts[-1];
        week_start = day_starts[0];
        today: list[SessionView] = [];
        week: list[TaskTotal] = [];
        for task in [root.shared --> [?:Task]] {
            days = [0 for _ in day_starts];
            for s in [task ->:Logged:-> [?:Session, started_at >= week_start]] {
                if s.started_at >= today_start {
                    today.append(
                        SessionView(
                            task_name=task.name,
                            started_at=s.started_at,
                            length=s.length,
                            completed=s.completed,
                        ),
                    );
                }
                idx = 0;
                for (i, start) in enumerate(day_starts) {
                    if s.started_at >= start {
                        idx = i;
                    }
                }
                days[idx] += s.length;
            }
            total = sum(days);
            if total > 0 {
                week.append(TaskTotal(task_name=task.name, seconds=total, days=days));
            }
        }
        today = sorted(today, key=lambda (x: SessionView) -> float { x.started_at });
        week = sorted(week, key=lambda (x: TaskTotal) -> int { -x.seconds });
        return HistoryView(
            today=today,
            today_total=sum([x.length for x in today]),
            week=week,
            week_total=sum([x.seconds for x in week]),
            day_starts=day_starts,
        );
    }
}

impl user_data_dir -> str {
    if sys.platform == "darwin" {
        return os.path.expanduser("~/Library/Application Support/Focusdesk");
    }
    if sys.platform == "win32" {
        return os.path.join(os.environ.get("APPDATA", os.path.expanduser("~")), "Focusdesk");
    }
    return os.path.join(
        os.environ.get("XDG_DATA_HOME", os.path.expanduser("~/.local/share")), "focusdesk"
    );
}
