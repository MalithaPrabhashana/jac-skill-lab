node Task {
    has name: str,
        done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

def add_dep(a: Task, b: Task, hard: bool = True) {
    a +>:DependsOn(hard=hard):+> b;
}

def hard_deps(t: Task) -> list[str] {
    deps = [t->:DependsOn:hard == True:->[?:Task]];
    return sorted([d.name for d in deps]);
}

def dependents(t: Task) -> list[str] {
    deps = [t<-:DependsOn:<-[?:Task]];
    return sorted([d.name for d in deps]);
}

def ready(tasks: list[Task]) -> list[str] {
    names: list[str] = [];
    for t in tasks {
        if t.done {
            continue;
        }
        deps = [t->:DependsOn:->[?:Task]];
        if all(d.done for d in deps) {
            names.append(t.name);
        }
    }
    return sorted(names);
}

walker CountPrereqs {
    has start: str = "",
        seen: set[str] = set();

    can collect with Task entry {
        for nxt in [here->:DependsOn:->[?:Task]] {
            nid = jid(nxt);
            if nid != self.start and nid not in self.seen {
                self.seen.add(nid);
                visit nxt;
            }
        }
    }
}

def all_prereqs(t: Task) -> int {
    w = (t spawn CountPrereqs(start=jid(t))) as CountPrereqs;
    return len(w.seen);
}

def drop_soft(t: Task) -> int {
    edges = [edge t->:DependsOn:hard == False:->];
    count = len(edges);
    for e in edges {
        del e;
    }
    return count;
}

with entry {
    a = Task(name="a");
    b = Task(name="b");
    c = Task(name="c", done=True);
    add_dep(a, b, True);
    add_dep(a, c, False);
    print("hard_deps(a):", hard_deps(a));
    print("dependents(b):", dependents(b));
    print("ready:", ready([a, b, c]));
    print("all_prereqs(a):", all_prereqs(a));
    print("drop_soft(a):", drop_soft(a));
}
