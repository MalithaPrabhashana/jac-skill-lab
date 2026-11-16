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

with entry {
    deploy = Task(name="deploy");
    run_tests = Task(name="run_tests");
    add_dep(deploy, run_tests);
    print("hard_deps(run_tests):", hard_deps(run_tests));
}
