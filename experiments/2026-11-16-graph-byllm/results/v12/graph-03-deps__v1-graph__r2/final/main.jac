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
    names = [d.name for d in [t ->:DependsOn:hard == True:->]];
    return sorted(names);
}

def dependents(t: Task) -> list[str] {
    names = [d.name for d in [t <-:DependsOn:<-]];
    return sorted(names);
}

def ready(tasks: list[Task]) -> list[str] {
    res: list[str] = [];
    for t in tasks {
        if t.done == False {
            all_done = True;
            for d in [t ->:DependsOn:->] {
                if d.done == False {
                    all_done = False;
                }
            }
            if all_done {
                res.append(t.name);
            }
        }
    }
    return sorted(res);
}

walker PrereqWalker {
    has seen: list[Task] = [];

    can step with Task entry {
        for nb in [here ->:DependsOn:->] {
            if nb not in self.seen {
                self.seen.append(nb);
                visit nb;
            }
        }
    }
}

def all_prereqs(t: Task) -> int {
    w = PrereqWalker();
    w.seen.append(t);
    t spawn w;
    return len(w.seen) - 1;
}

def drop_soft(t: Task) -> int {
    soft_edges = [edge t ->:DependsOn:hard == False:->];
    n = len(soft_edges);
    del [edge t ->:DependsOn:hard == False:->];
    return n;
}

with entry {
    a = Task(name="design");
    b = Task(name="implement");
    c = Task(name="test");
    d = Task(name="deploy");

    add_dep(b, a, True);
    add_dep(c, b, True);
    add_dep(d, c, False);
    add_dep(d, a, True);

    print(hard_deps(d));
    print(dependents(a));
    print(ready([a, b, c, d]));
    print(all_prereqs(d));
    print(drop_soft(d));
    print(hard_deps(d));
}
