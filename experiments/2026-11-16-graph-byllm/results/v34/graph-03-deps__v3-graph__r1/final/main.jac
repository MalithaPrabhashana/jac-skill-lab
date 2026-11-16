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
        deps = [t ->:DependsOn:->];
        blocked = False;
        for d in deps {
            if not d.done {
                blocked = True;
            }
        }
        if not blocked {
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
    build = Task(name="build");
    test_task = Task(name="test", done=True);
    deploy = Task(name="deploy");
    docs = Task(name="docs");

    add_dep(build, design, hard=True);
    add_dep(test_task, build, hard=True);
    add_dep(deploy, test_task, hard=True);
    add_dep(deploy, docs, hard=False);
    add_dep(docs, design, hard=True);
    add_dep(design, deploy, hard=False);

    design.done = True;

    print(hard_deps(deploy));
    print(dependents(design));
    print(ready([design, build, test_task, deploy, docs]));
    print(all_prereqs(deploy));
    print(drop_soft(deploy));
    print(hard_deps(deploy));
}
