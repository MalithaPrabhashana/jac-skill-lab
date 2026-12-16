impl Store.add(title: str) -> Task {
    t = Task(id=self.next_id, title=title);
    self.next_id += 1;
    self.tasks.append(t);
    return t;
}

impl Store.find(id: int) -> Task | None {
    for t in self.tasks {
        if t.id == id {
            return t;
        }
    }
    return None;
}

impl Store.reaches(start: int, target: int) -> bool {
    seen: set[int] = set();
    queue: list[int] = [start];
    while queue {
        current = queue.pop();
        if current == target {
            return True;
        }
        if current in seen {
            continue;
        }
        seen.add(current);
        task = self.find(current);
        if task is not None {
            queue += task.deps;
        }
    }
    return False;
}

impl Store.depend(id: int, on: int) -> str | None {
    if id == on {
        return "a task cannot depend on itself";
    }
    dependent = self.find(id);
    if dependent is None {
        return f"no task #{id}";
    }
    prereq = self.find(on);
    if prereq is None {
        return f"no task #{on}";
    }
    if self.reaches(on, id) {
        return f"#{on} already depends on #{id}, directly or indirectly";
    }
    if on not in dependent.deps {
        dependent.deps.append(on);
    }
    return None;
}

impl Store.complete(id: int) -> bool {
    task = self.find(id);
    if task is None {
        return False;
    }
    task.done = True;
    return True;
}

impl Store.ready -> list[Task] {
    result: list[Task] = [];
    for t in self.tasks {
        if t.done {
            continue;
        }
        blocked = False;
        for dep_id in t.deps {
            dep = self.find(dep_id);
            if dep is None or not dep.done {
                blocked = True;
                break;
            }
        }
        if not blocked {
            result.append(t);
        }
    }
    return result;
}

impl Store.to_json -> str {
    rows: list[dict[str, any]] = [
        {"id": t.id, "title": t.title, "done": t.done, "deps": t.deps}
        for t in self.tasks
    ];
    doc: dict[str, any] = {"next_id": self.next_id, "tasks": rows};
    return json.dumps(doc, indent=2);
}

impl Store.from_json(text: str) -> Store {
    data: dict[str, any] = json.loads(text);
    store = Store();
    store.next_id = data["next_id"];
    rows: list[any] = data["tasks"];
    for row in rows {
        r: dict[str, any] = row;
        deps: list[int] = r["deps"];
        store.tasks.append(Task(id=r["id"], title=r["title"], done=r["done"], deps=deps));
    }
    return store;
}

impl Store.load(path: str) -> Store {
    if not os.path.exists(path) {
        return Store();
    }
    with open(path, "r") as f {
        text = f.read();
    }
    return Store.from_json(text);
}

impl Store.save(path: str) {
    os.makedirs(os.path.dirname(path), exist_ok=True);
    with open(path, "w") as f {
        f.write(self.to_json());
    }
}
