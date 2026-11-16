node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

def add_dep(a: Task, b: Task, hard: bool = True) -> None {
    a +>:DependsOn(hard=hard):+> b;
}

def hard_deps(t: Task) -> list[str] {
    deps = [t ->:DependsOn:hard == True:->];
    return sorted([d.name for d in deps]);
}

def dependents(t: Task) -> list[str] {
    deps = [t <-:DependsOn:<-];
    return sorted([d.name for d in deps]);
}

def ready(tasks: list[Task]) -> list[str] {
    result: list[str] = [];
    for task in tasks {
        if task.done {
            continue;
        }
        deps = [task ->:DependsOn:->];
        all_done = True;
        for d in deps {
            if not d.done {
                all_done = False;
                break;
            }
        }
        if all_done {
            result.append(task.name);
        }
    }
    return sorted(result);
}

walker PrereqCollector {
    has origin_id: str = "";
    has visited: list[str] = [];

    can on_task with Task entry {
        for n in [here ->:DependsOn:->] {
            key = jid(n);
            if key == self.origin_id {
                continue;
            }
            if key not in self.visited {
                self.visited.append(key);
                visit n;
            }
        }
    }
}

def all_prereqs(t: Task) -> int {
    w = PrereqCollector(origin_id=jid(t));
    t spawn w;
    return len(w.visited);
}

def drop_soft(t: Task) -> int {
    edges = [edge t ->:DependsOn:hard == False:->];
    count = len(edges);
    del edges;
    return count;
}

with entry:__main__ {
    a = Task(name="design");
    b = Task(name="implement");
    c = Task(name="test");
    d = Task(name="docs");
    e = Task(name="cleanup");

    add_dep(b, a, True);
    add_dep(c, b, True);
    add_dep(d, a, False);
    add_dep(a, e, False);

    print("hard_deps(implement) =", hard_deps(b));
    print("dependents(design) =", dependents(a));
    print("ready =", ready([a, b, c, d]));
    print("all_prereqs(test) =", all_prereqs(c));
    print("dropped soft from design =", drop_soft(a));
}
