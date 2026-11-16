node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {
    has hard: bool = True;
}

def add_dep(a: Task, b: Task, hard: bool = True) -> None {
    a +>:DependsOn:hard=hard:+> b;
}

def hard_deps(t: Task) -> list[str] {
    names = [n.name for n in [t ->:DependsOn:hard==True:->]];
    return sorted(names);
}

def dependents(t: Task) -> list[str] {
    names = [n.name for n in [t <-:DependsOn:<-]];
    return sorted(names);
}

def ready(tasks: list[Task]) -> list[str] {
    names: list[str] = [];
    for t in tasks {
        if t.done {
            continue;
        }
        deps = [t ->:DependsOn:->];
        if all(d.done for d in deps) {
            names.append(t.name);
        }
    }
    return sorted(names);
}

walker PrereqCollector {
    has visited: set[Task] = set();

    can collect with Task entry {
        for n in [here ->:DependsOn:->] {
            if n not in self.visited {
                self.visited.add(n);
                visit n;
            }
        }
    }
}

def all_prereqs(t: Task) -> int {
    w = PrereqCollector(visited={t});
    t spawn w;
    return len(w.visited) - 1;
}

def drop_soft(t: Task) -> int {
    targets = [t ->:DependsOn:hard==False:->];
    for target in targets {
        t del ->:DependsOn:hard==False:-> target;
    }
    return len(targets);
}

with entry {
    deploy = Task(name="deploy");
    run_tests = Task(name="run_tests");
    build = Task(name="build", done=True);
    lint = Task(name="lint", done=True);

    add_dep(deploy, run_tests);
    add_dep(run_tests, build);
    add_dep(run_tests, lint, hard=False);

    print("hard_deps(run_tests):", hard_deps(run_tests));
    print("dependents(build):", dependents(build));
    print("ready:", ready([deploy, run_tests, build, lint]));
    print("all_prereqs(deploy):", all_prereqs(deploy));
    print("drop_soft(run_tests):", drop_soft(run_tests));
    print("hard_deps(run_tests) after drop_soft:", hard_deps(run_tests));
}
