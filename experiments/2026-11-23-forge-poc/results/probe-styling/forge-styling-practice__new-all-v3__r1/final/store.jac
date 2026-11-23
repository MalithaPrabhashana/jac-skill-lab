node Task {
    has title: str,
        completed: bool = False;
}

def:protect add_task(title: str) -> Task | None {
    if not title.strip() { return None; }
    return root ++> Task(title=title.strip());
}

def:protect list_tasks -> list[Task] {
    return [root -->][?:Task];
}

def:protect toggle_task(task_id: str) -> bool {
    for task in [root -->][?:Task] {
        if jid(task) == task_id {
            task.completed = not task.completed;
            return True;
        }
    }
    return False;
}

def:protect delete_task(task_id: str) -> bool {
    for task in [root -->][?:Task] {
        if jid(task) == task_id {
            del task;
            return True;
        }
    }
    return False;
}

walker:protect ListIncomplete {
    has reports: list[Task] = [];
    can start with Root entry { visit [-->][?:Task]; }
    can each with Task entry {
        if not here.completed { report here; }
    }
}
