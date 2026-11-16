node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {}

def all_tasks -> list[Task] {
    return [root -->];
}

def topo_order -> list[str] {
    tasks = all_tasks();
    deps: dict[str, list[str]] = {};
    by_name: dict[str, Task] = {};
    for t in tasks {
        by_name[t.name] = t;
        deps[t.name] = [p.name for p in [t ->:DependsOn:->]];
    }

    order: list[str] = [];
    placed: set[str] = set();

    def visit_name(name: str) {
        if name in placed {
            return;
        }
        placed.add(name);
        for dep_name in deps[name] {
            visit_name(dep_name);
        }
        order.append(name);
    }

    for t in tasks {
        visit_name(t.name);
    }
    return order;
}

def ready_tasks -> list[str] {
    result: list[str] = [];
    for t in all_tasks() {
        if t.done {
            continue;
        }
        prereqs = [t ->:DependsOn:->];
        if all(p.done for p in prereqs) {
            result.append(t.name);
        }
    }
    return result;
}

walker CycleCheck {
    has cycle: list[str] = [];

    can start with Root entry {
        tasks: list[Task] = [-->];
        deps: dict[str, list[str]] = {};
        for t in tasks {
            deps[t.name] = [p.name for p in [t ->:DependsOn:->]];
        }

        visiting: set[str] = set();
        visited: set[str] = set();
        stack: list[str] = [];

        def dfs(name: str) -> bool {
            if name in visited {
                return False;
            }
            if name in visiting {
                idx = stack.index(name);
                self.cycle = stack[idx:] + [name];
                return True;
            }
            visiting.add(name);
            stack.append(name);
            for dep_name in deps[name] {
                if dfs(dep_name) {
                    return True;
                }
            }
            stack.pop();
            visiting.remove(name);
            visited.add(name);
            return False;
        }

        for t in tasks {
            if dfs(t.name) {
                break;
            }
        }
    }
}

with entry {
    for old in [root -->] {
        del old;
    }

    design = Task(name="design");
    build = Task(name="build");
    qa = Task(name="test");
    deploy = Task(name="deploy");
    docs = Task(name="docs");

    root ++> design;
    root ++> build;
    root ++> qa;
    root ++> deploy;
    root ++> docs;

    build +>:DependsOn:+> design;
    qa +>:DependsOn:+> build;
    deploy +>:DependsOn:+> qa;
    docs +>:DependsOn:+> design;

    print("Task graph: design <- build <- test <- deploy, design <- docs");

    print("Topological order (deps before dependents):");
    print(topo_order());

    print("Ready tasks before anything is done:");
    print(ready_tasks());

    design.done = True;
    print("Marked 'design' done. Ready tasks now:");
    print(ready_tasks());

    build.done = True;
    docs.done = True;
    print("Marked 'build' and 'docs' done. Ready tasks now:");
    print(ready_tasks());

    cc = CycleCheck() spawn root;
    if cc.cycle {
        print("Cycle detected among tasks: " + str(cc.cycle));
    } else {
        print("No cycle detected.");
    }

    deploy +>:DependsOn:+> deploy;
    cc2 = CycleCheck() spawn root;
    if cc2.cycle {
        print("After adding a self-dependency, cycle detected on: " + str(cc2.cycle));
    } else {
        print("No cycle detected.");
    }
}
