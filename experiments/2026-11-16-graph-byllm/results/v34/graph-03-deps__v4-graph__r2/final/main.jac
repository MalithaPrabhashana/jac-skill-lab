node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

walker CollectPrereqs {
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
    names: list[str] = [];
    for t in tasks {
        if t.done {
            continue;
        }
        deps = [t ->:DependsOn:->];
        all_done = True;
        for d in deps {
            if not d.done {
                all_done = False;
            }
        }
        if all_done {
            names.append(t.name);
        }
    }
    return sorted(names);
}

def all_prereqs(t: Task) -> int {
    w = CollectPrereqs();
    t spawn w;
    count = 0;
    for n in w.seen {
        if n != t {
            count += 1;
        }
    }
    return count;
}

def drop_soft(t: Task) -> int {
    n = len([edge t ->:DependsOn:hard == False:->]);
    del [edge t ->:DependsOn:hard == False:->];
    return n;
}

with entry:__main__ {
    a = Task(name="a");
    b = Task(name="b");
    c = Task(name="c");
    d = Task(name="d");

    add_dep(a, b, True);
    add_dep(a, c, False);
    add_dep(b, d);
    add_dep(c, a, True);

    print(hard_deps(a));
    print(dependents(a));
    print(ready([a, b, c, d]));
    print(all_prereqs(a));
    print(drop_soft(a));
    print(hard_deps(a));
}
