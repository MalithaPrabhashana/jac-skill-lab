node Task {
    has title: str,
        done: bool = False;
}

def:protect add_task(title: str) -> Task | None {
    if not title.strip() { return None; }
    return root ++> Task(title=title.strip());
}

def:protect list_tasks -> list[Task] {
    return [root -->][?:Task];
}

def:protect toggle_task(task_id: str) -> bool {
    for t in [root -->][?:Task] {
        if jid(t) == task_id {
            t.done = not t.done;
            return True;
        }
    }
    return False;
}

def:protect remove_task(task_id: str) -> bool {
    for t in [root -->][?:Task] {
        if jid(t) == task_id {
            del t;
            return True;
        }
    }
    return False;
}

walker:protect TaskStats {
    has total: int = 0,
        done: int = 0;

    can start with Root entry {
        visit [-->][?:Task];
    }

    can each with Task entry {
        self.total += 1;
        if here.done { self.done += 1; }
    }
}
