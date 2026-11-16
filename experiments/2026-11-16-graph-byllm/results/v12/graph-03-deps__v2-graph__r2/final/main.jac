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
        all_done = True;
        for d in [t ->:DependsOn:->] {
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
    n = len([edge t ->:DependsOn:hard == False:->]);
    del [edge t ->:DependsOn:hard == False:->];
    return n;
}

with entry:__main__ {
    design = Task(name="design");
    backend = Task(name="backend");
    frontend = Task(name="frontend");
    docs = Task(name="docs");
    deploy = Task(name="deploy");

    add_dep(backend, design, hard=True);
    add_dep(frontend, design, hard=True);
    add_dep(frontend, backend, hard=False);
    add_dep(docs, backend, hard=False);
    add_dep(deploy, backend, hard=True);
    add_dep(deploy, frontend, hard=True);

    design.done = True;

    print(hard_deps(deploy));
    print(dependents(backend));
    print(ready([design, backend, frontend, docs, deploy]));
    print(all_prereqs(deploy));
    print(drop_soft(frontend));
    print(hard_deps(frontend));
}
