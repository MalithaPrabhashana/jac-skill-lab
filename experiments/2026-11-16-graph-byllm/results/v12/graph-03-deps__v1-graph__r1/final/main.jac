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
    result: list[str] = [];
    for n in [t ->:DependsOn:hard == True:->] {
        result.append(n.name);
    }
    result.sort();
    return result;
}

def dependents(t: Task) -> list[str] {
    result: list[str] = [];
    for n in [t <-:DependsOn:<-] {
        result.append(n.name);
    }
    result.sort();
    return result;
}

def ready(tasks: list[Task]) -> list[str] {
    result: list[str] = [];
    for t in tasks {
        if t.done {
            continue;
        }
        all_done = True;
        for d in [t ->:DependsOn:->] {
            if d.done == False {
                all_done = False;
            }
        }
        if all_done {
            result.append(t.name);
        }
    }
    result.sort();
    return result;
}

walker PrereqWalker {
    has seen: list[Task] = [];

    can step with Task entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:DependsOn:->];
    }
}

def all_prereqs(t: Task) -> int {
    w = PrereqWalker();
    t spawn w;
    return len(w.seen) - 1;
}

def drop_soft(t: Task) -> int {
    doomed = [edge t ->:DependsOn:hard == False:->];
    count = len(doomed);
    del [edge t ->:DependsOn:hard == False:->];
    return count;
}

with entry {
    t1 = Task(name="design");
    t2 = Task(name="implement");
    t3 = Task(name="test");
    t4 = Task(name="docs");

    add_dep(t2, t1, True);
    add_dep(t3, t2, True);
    add_dep(t3, t4, False);

    print("hard_deps(test):", hard_deps(t3));
    print("dependents(implement):", dependents(t2));
    print("ready:", ready([t1, t2, t3, t4]));
    print("all_prereqs(test):", all_prereqs(t3));
    print("dropped soft:", drop_soft(t3));
    print("hard_deps(test) after drop:", hard_deps(t3));
}
