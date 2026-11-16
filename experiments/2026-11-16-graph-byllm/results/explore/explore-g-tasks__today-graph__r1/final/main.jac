"""Project task dependency graph: topological order, cycle detection, ready tasks."""

node Task {
    has name: str;
    has done: bool = False;
}

edge DependsOn: Task --> Task {}

def add_dependency(task: Task, depends_on: Task) {
    task +>:DependsOn:+> depends_on;
}

def topo_visit(t: Task, visited: dict[str, bool], order: list[Task]) -> None {
    tid = jid(t);
    if visited.get(tid, False) {
        return;
    }
    visited[tid] = True;
    for dep in [t ->:DependsOn:->] {
        topo_visit(dep, visited, order);
    }
    order.append(t);
}

def topological_order(tasks: list[Task]) -> list[Task] {
    visited: dict[str, bool] = {};
    order: list[Task] = [];
    for t in tasks {
        topo_visit(t, visited, order);
    }
    return order;
}

def ready_tasks(tasks: list[Task]) -> list[Task] {
    ready: list[Task] = [];
    for t in tasks {
        if t.done {
            continue;
        }
        blocked = False;
        for dep in [t ->:DependsOn:->] {
            if not dep.done {
                blocked = True;
                break;
            }
        }
        if not blocked {
            ready.append(t);
        }
    }
    return ready;
}

walker CycleDetector {
    has stack: list[Task] = [];
    has in_stack: dict[str, bool] = {};
    has visited: dict[str, bool] = {};
    has cycle: list[Task] = [];
    has reports: list[list[Task]] = [];

    can start with Root entry {
        visit :0: [-->[?:Task]];
    }

    can enter_task with Task entry {
        if len(self.cycle) > 0 {
            skip;
        }
        tid = jid(here);
        if self.in_stack.get(tid, False) {
            idx = 0;
            for i in range(len(self.stack)) {
                if jid(self.stack[i]) == tid {
                    idx = i;
                    break;
                }
            }
            self.cycle = self.stack[idx:];
            skip;
        }
        if self.visited.get(tid, False) {
            skip;
        }
        self.visited[tid] = True;
        self.in_stack[tid] = True;
        self.stack.append(here);
        visit :0: [here ->:DependsOn:->];
    }

    can exit_task with Task exit {
        tid = jid(here);
        if self.in_stack.get(tid, False) {
            self.in_stack[tid] = False;
        }
        if len(self.stack) > 0 and jid(self.stack[-1]) == tid {
            self.stack.pop();
        }
    }

    can finish with Root exit {
        report self.cycle;
    }
}

def find_cycle -> list[Task] {
    result = root spawn CycleDetector();
    if len(result.reports) > 0 {
        return result.reports[0];
    }
    return [];
}

with entry:__main__ {
    # Build a small DAG:
    #   design --> (nothing)
    #   backend depends on design
    #   frontend depends on design
    #   integration depends on backend, frontend
    #   deploy depends on integration
    design = root ++> Task(name="design");
    backend = root ++> Task(name="backend");
    frontend = root ++> Task(name="frontend");
    integration = root ++> Task(name="integration");
    deploy = root ++> Task(name="deploy");

    add_dependency(backend, design);
    add_dependency(frontend, design);
    add_dependency(integration, backend);
    add_dependency(integration, frontend);
    add_dependency(deploy, integration);

    all_tasks = [design, backend, frontend, integration, deploy];

    print("=== Topological order (deps before task) ===");
    order = topological_order(all_tasks);
    print([t.name for t in order]);

    print("\n=== Cycle detection on acyclic graph ===");
    cyc = find_cycle();
    if len(cyc) == 0 {
        print("no cycle found");
    } else {
        print("cycle: " + str([t.name for t in cyc]));
    }

    print("\n=== Ready tasks before anything is done ===");
    print([t.name for t in ready_tasks(all_tasks)]);

    design.done = True;
    print("\n=== Ready tasks after marking 'design' done ===");
    print([t.name for t in ready_tasks(all_tasks)]);

    backend.done = True;
    frontend.done = True;
    print("\n=== Ready tasks after marking 'backend' and 'frontend' done ===");
    print([t.name for t in ready_tasks(all_tasks)]);

    print("\n=== Introducing a cycle: design now depends on deploy ===");
    add_dependency(design, deploy);
    cyc2 = find_cycle();
    if len(cyc2) == 0 {
        print("no cycle found");
    } else {
        print("cycle detected: " + str([t.name for t in cyc2]));
    }
}
