impl data_dir -> str {
    given = os.environ.get("FOCUSDESK_DATA_DIR", "");
    if given != "" {
        return given;
    }
    home = os.path.expanduser("~");
    if sys.platform == "darwin" {
        return os.path.join(home, "Library", "Application Support", "Focusdesk");
    }
    if sys.platform == "win32" {
        return os.path.join(os.environ.get("APPDATA", home), "Focusdesk");
    }
    base = os.environ.get("XDG_DATA_HOME", "");
    if base == "" {
        base = os.path.join(home, ".local", "share");
    }
    return os.path.join(base, "focusdesk");
}

impl data_file -> str {
    return os.path.join(data_dir(), "focusdesk.json");
}

impl load -> Data {
    path = data_file();
    if not os.path.exists(path) {
        return Data();
    }
    try {
        with open(path, "r", encoding="utf-8") as f {
            text = f.read();
        }
        return decode[Data](json.loads(text));
    } except Exception as e {
        aside = path + ".unreadable-" + str(int(time.time()));
        print(f"focusdesk: {path} could not be read ({e}); it is kept as {aside}", file=sys.stderr);
        os.replace(path, aside);
        return Data();
    }
}

impl save(d: Data) {
    path = data_file();
    os.makedirs(os.path.dirname(path), exist_ok=True);
    part = path + ".part";
    with open(part, "w", encoding="utf-8") as f {
        f.write(json.dumps(encode(d), indent=1));
        f.flush();
        os.fsync(f.fileno());
    }
    os.replace(part, path);
}

impl current -> Data {
    if len(held) == 0 {
        held.append(load());
    }
    return held[0];
}

impl change(does: Callable[[Data, float], bool]) -> Snapshot {
    with lock {
        d = current();
        now = time.time();
        moved = advance(d, now);
        changed = does(d, now);
        if moved or changed {
            save(d);
        }
        return snapshot_of(d, now);
    }
}

impl snapshot -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { False });
}

impl new_task(name: str) -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { add_task(d, name) });
}

impl change_task_name(task_id: str, name: str) -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { rename_task(d, task_id, name) });
}

impl delete_task(task_id: str) -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { remove_task(d, task_id, now) });
}

impl begin(task_id: str) -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { start_focus(d, task_id, now) });
}

impl hold -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { pause(d, now) });
}

impl carry_on -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { resume(d, now) });
}

impl finish -> Snapshot {
    return change(lambda (d: Data, now: float) -> bool { stop(d, now) });
}

impl dismiss -> Snapshot {
    return change(
        lambda (d: Data, now: float) -> bool {
            if d.timer.alert == "" {
                return False;
            }
            d.timer.alert = "";
            return True;
        },
    );
}

impl change_settings(focus_minutes: int, break_minutes: int, sound: bool) -> Snapshot {
    return change(
        lambda (d: Data, now: float) -> bool {
            d.settings = Settings(
                focus_minutes=max(1, min(180, focus_minutes)),
                break_minutes=max(1, min(60, break_minutes)),
                sound=sound,
            );
            return True;
        },
    );
}

impl get_history -> History {
    with lock {
        d = current();
        now = time.time();
        if advance(d, now) {
            save(d);
        }
        return history_of(d, now);
    }
}

impl task_label(d: Data, s: Session) -> str {
    t = find_task(d, s.task_id);
    if t is not None {
        return t.name;
    }
    return s.task_name + " (removed)";
}

impl history_of(d: Data, now: float) -> History {
    today = datetime.fromtimestamp(now).date();
    first = today - timedelta(days=6);
    days: list[date] = [first + timedelta(days=i) for i in range(7)];
    labels = [("Today" if day == today else day.strftime("%a %d")) for day in days];
    rows: list[SessionRow] = [];
    today_total = 0;
    order: list[str] = [];
    names: dict[str, str] = {};
    per: dict[str, list[int]] = {};
    day_totals = [0, 0, 0, 0, 0, 0, 0];
    for s in sorted(d.sessions, key=lambda (x: Session) -> float { x.start }) {
        at = datetime.fromtimestamp(s.start);
        day = at.date();
        if day == today {
            rows.append(
                SessionRow(
                    task_name=task_label(d, s),
                    start_label=at.strftime("%H:%M"),
                    seconds=s.seconds,
                    completed=s.completed,
                ),
            );
            today_total += s.seconds;
        }
        if day < first or day > today {
            continue;
        }
        i = (day - first).days;
        if s.task_id not in per {
            per[s.task_id] = [0, 0, 0, 0, 0, 0, 0];
            order.append(s.task_id);
        }
        names[s.task_id] = task_label(d, s);
        per[s.task_id][i] = per[s.task_id][i] + s.seconds;
        day_totals[i] = day_totals[i] + s.seconds;
    }
    totals = [TaskTotal(task_name=names[k], total=sum(per[k]), per_day=per[k]) for k in order];
    totals = sorted(totals, key=lambda (x: TaskTotal) -> int { -x.total });
    return History(
        today=rows,
        today_total=today_total,
        days=labels,
        totals=totals,
        day_totals=day_totals,
        week_total=sum(day_totals),
    );
}
