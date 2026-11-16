node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

walker PrereqCollector {
    has start_key: str = "";
    has visited: list[str] = [];

    can collect with Task entry {
        key = jid(here);
        if key != self.start_key {
            if key in self.visited {
                skip;
            }
            self.visited.append(key);
        }
        visit [here ->:DependsOn:->];
    }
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
    for t in tasks {
        if t.done {
            continue;
        }
        deps = [t ->:DependsOn:->];
        all_done = True;
        for d in deps {
            if not d.done {
                all_done = False;
                break;
            }
        }
        if all_done {
            result.append(t.name);
        }
    }
    return sorted(result);
}

def all_prereqs(t: Task) -> int {
    w = t spawn PrereqCollector(start_key=jid(t));
    return len(w.visited);
}

def drop_soft(t: Task) -> int {
    soft_edges = [edge t ->:DependsOn:hard == False:->];
    count = len(soft_edges);
    del [edge t ->:DependsOn:hard == False:->];
    return count;
}

with entry:__main__ {
    a = root ++> Task(name="a");
    b = root ++> Task(name="b", done=True);
    c = root ++> Task(name="c", done=True);

    add_dep(a, b, True);
    add_dep(a, c, False);

    print("hard_deps(a):", hard_deps(a));
    print("dependents(b):", dependents(b));
    print("ready:", ready([a, b, c]));
    print("all_prereqs(a):", all_prereqs(a));
    print("drop_soft(a):", drop_soft(a));
}
