node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

walker Prereqs {
    has seen: list[Task] = [];

    can step with Task entry {
        if here in self.seen {
            skip;
        }
        self.seen.append(here);
        visit [here ->:DependsOn:->];
    }
}

def add_dep(a: Task, b: Task, hard: bool = True) -> None {
    a +>:DependsOn(hard=hard):+> b;
}

def hard_deps(t: Task) -> list[str] {
    return sorted([d.name for d in [t ->:DependsOn:hard == True:->]]);
}

def dependents(t: Task) -> list[str] {
    return sorted([d.name for d in [t <-:DependsOn:<-]]);
}

def ready(tasks: list[Task]) -> list[str] {
    out: list[str] = [];
    for t in tasks {
        if not t.done and all([d.done for d in [t ->:DependsOn:->]]) {
            out.append(t.name);
        }
    }
    return sorted(out);
}

def all_prereqs(t: Task) -> int {
    w = Prereqs();
    t spawn w;
    return len([x for x in w.seen if x != t]);
}

def drop_soft(t: Task) -> int {
    soft = [t ->:DependsOn:hard == False:->];
    n = len(soft);
    del [edge t ->:DependsOn:hard == False:->];
    return n;
}

with entry:__main__ {
    a = Task(name="a");
    b = Task(name="b");
    add_dep(a, b);
    print(hard_deps(a), all_prereqs(a));
}
