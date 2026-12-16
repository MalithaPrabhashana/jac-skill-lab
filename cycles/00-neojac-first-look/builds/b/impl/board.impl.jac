impl Board.add(title: str) -> Task {
    t = Task(id=self.next_id, title=title);
    self.tasks[t.id] = t;
    self.next_id += 1;
    return t;
}

impl Board.get(task_id: int) -> Task {
    if task_id not in self.tasks {
        raise ValueError(f"no task #{task_id}");
    }
    return self.tasks[task_id];
}

impl Board.depend(task_id: int, on: int) {
    task = self.get(task_id);
    dep = self.get(on);
    if task.id == dep.id {
        raise ValueError("a task cannot depend on itself");
    }
    if self.leads_to(dep.id, task.id) {
        raise ValueError(f"#{on} already depends on #{task_id}; that would be a cycle");
    }
    if dep.id not in task.deps {
        task.deps.append(dep.id);
    }
}

impl Board.complete(task_id: int) {
    task = self.get(task_id);
    task.done = True;
}

impl Board.leads_to(start: int, target: int) -> bool {
    if start == target {
        return True;
    }
    seen: set[int] = set();
    stack = [start];
    while stack {
        cur = stack.pop();
        if cur in seen {
            continue;
        }
        seen.add(cur);
        for d in self.tasks[cur].deps {
            if d == target {
                return True;
            }
            stack.append(d);
        }
    }
    return False;
}

impl Board.ready -> list[Task] {
    return sorted(
        [t for t in self.tasks.values() if not t.done and all(self.tasks[d].done for d in t.deps)],
        key=lambda (t: Task) -> int { t.id },
    );
}

impl Board.all_tasks -> list[Task] {
    return sorted(self.tasks.values(), key=lambda (t: Task) -> int { t.id });
}
