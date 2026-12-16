impl default_settings -> Settings {
    return Settings(focus_minutes=25, break_minutes=5, sound=True);
}

impl idle_timer -> Timer {
    return Timer(
        phase="idle",
        task_id="",
        task_name="",
        started=0.0,
        ends_at=0.0,
        remaining=0.0,
        paused=False,
        planned=0,
        alert="",
        alert_id=0,
    );
}

impl new_id(d: Data, prefix: str) -> str {
    n = d.next_id;
    d.next_id = n + 1;
    return f"{prefix}{n}";
}

impl find_task(d: Data, task_id: str) -> Task | None {
    for t in d.tasks {
        if t.id == task_id {
            return t;
        }
    }
    return None;
}

impl clean_name(name: str) -> str {
    return " ".join(name.split())[0:80];
}

impl add_task(d: Data, name: str) -> bool {
    text = clean_name(name);
    if text == "" {
        return False;
    }
    d.tasks = d.tasks + [Task(id=new_id(d, "t"), name=text)];
    return True;
}

impl rename_task(d: Data, task_id: str, name: str) -> bool {
    text = clean_name(name);
    t = find_task(d, task_id);
    if t is None or text == "" or text == t.name {
        return False;
    }
    t.name = text;
    if d.timer.task_id == task_id {
        d.timer.task_name = text;
    }
    return True;
}

impl remove_task(d: Data, task_id: str, now: float) -> bool {
    if find_task(d, task_id) is None {
        return False;
    }
    if d.timer.phase != "idle" and d.timer.task_id == task_id {
        stop(d, now);
    }
    d.tasks = [t for t in d.tasks if t.id != task_id];
    return True;
}

impl start_focus(d: Data, task_id: str, now: float) -> bool {
    t = find_task(d, task_id);
    if t is None {
        return False;
    }
    if d.timer.phase != "idle" {
        stop(d, now);
    }
    planned = d.settings.focus_minutes * 60;
    tm = d.timer;
    tm.phase = "focus";
    tm.task_id = t.id;
    tm.task_name = t.name;
    tm.started = now;
    tm.planned = planned;
    tm.ends_at = now + float(planned);
    tm.remaining = float(planned);
    tm.paused = False;
    tm.alert = "";
    return True;
}

impl left(t: Timer, now: float) -> float {
    if t.phase == "idle" {
        return 0.0;
    }
    if t.paused {
        return t.remaining;
    }
    return max(0.0, t.ends_at - now);
}

impl pause(d: Data, now: float) -> bool {
    tm = d.timer;
    if tm.phase == "idle" or tm.paused {
        return False;
    }
    tm.remaining = left(tm, now);
    tm.paused = True;
    return True;
}

impl resume(d: Data, now: float) -> bool {
    tm = d.timer;
    if tm.phase == "idle" or not tm.paused {
        return False;
    }
    tm.ends_at = now + tm.remaining;
    tm.paused = False;
    return True;
}

impl stop(d: Data, now: float) -> bool {
    tm = d.timer;
    if tm.phase == "idle" {
        return False;
    }
    if tm.phase == "focus" {
        focused = int(float(tm.planned) - left(tm, now));
        if focused >= 60 {
            record(d, focused, False);
        }
    }
    alert_id = tm.alert_id;
    d.timer = idle_timer();
    d.timer.alert_id = alert_id;
    return True;
}

impl raise_alert(d: Data, what: str) {
    d.timer.alert = what;
    d.timer.alert_id = d.timer.alert_id + 1;
}

impl record(d: Data, seconds: int, completed: bool) {
    tm = d.timer;
    d.sessions = d.sessions + [
        Session(
            id=new_id(d, "s"),
            task_id=tm.task_id,
            task_name=tm.task_name,
            start=tm.started,
            seconds=seconds,
            completed=completed,
        ),
    ];
}

impl advance(d: Data, now: float) -> bool {
    tm = d.timer;
    changed = False;
    if tm.phase == "focus" and not tm.paused and now >= tm.ends_at {
        record(d, tm.planned, True);
        brk = d.settings.break_minutes * 60;
        tm.phase = "break";
        tm.planned = brk;
        tm.ends_at = tm.ends_at + float(brk);
        tm.remaining = float(brk);
        raise_alert(d, "focus_done");
        changed = True;
    }
    if tm.phase == "break" and not tm.paused and now >= tm.ends_at {
        alert_id = tm.alert_id;
        task_id = tm.task_id;
        task_name = tm.task_name;
        d.timer = idle_timer();
        d.timer.task_id = task_id;
        d.timer.task_name = task_name;
        d.timer.alert_id = alert_id;
        raise_alert(d, "break_done");
        changed = True;
    }
    return changed;
}

impl snapshot_of(d: Data, now: float) -> Snapshot {
    return Snapshot(tasks=d.tasks, settings=d.settings, timer=d.timer, now=now);
}
