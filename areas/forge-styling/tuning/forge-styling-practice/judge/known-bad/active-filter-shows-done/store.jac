"""Tasks on the user's root, plus a per-user dark-mode preference."""

node Task {
    has title: str,
        done: bool = False;
}

node Settings {
    has dark: bool = False;
}

obj TaskSummary {
    has id: str = "",
        title: str = "",
        done: bool = False;
}

def find_task(task_id: str) -> Task | None {
    for t in [root -->][?:Task] {
        if jid(t) == task_id {
            return t;
        }
    }
    return None;
}

def find_settings -> Settings {
    found = [root -->][?:Settings];
    if len(found) > 0 {
        return found[0];
    }
    made = root ++> Settings();
    return made;
}

def:protect add_task(title: str) -> TaskSummary | None {
    clean = title.strip();
    if clean == "" {
        return None;
    }
    made = root ++> Task(title=clean);
    return TaskSummary(id=jid(made), title=clean, done=False);
}

def:protect list_tasks -> list[TaskSummary] {
    return [TaskSummary(id=jid(t), title=t.title, done=t.done) for t in [root -->][?:Task]];
}

def:protect toggle_task(task_id: str) -> bool {
    t = find_task(task_id);
    if t is None {
        return False;
    }
    t.done = not t.done;
    return True;
}

def:protect delete_task(task_id: str) -> bool {
    t = find_task(task_id);
    if t is None {
        return False;
    }
    del t;
    return True;
}

def:protect get_dark_mode -> bool {
    return find_settings().dark;
}

def:protect set_dark_mode(value: bool) -> bool {
    s = find_settings();
    s.dark = value;
    return s.dark;
}
