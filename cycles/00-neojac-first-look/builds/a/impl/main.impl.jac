impl data_path -> str {
    return os.path.join(os.path.expanduser("~"), ".tasks-cli", "tasks.json");
}

impl parse_id(s: str) -> int | None {
    try {
        return int(s);
    } except ValueError {
        return None;
    }
}

impl print_usage {
    print("usage:");
    print("  tasks add <title...>      add a new task");
    print("  tasks depend <id> <on>    say task <id> depends on task <on>");
    print("  tasks done <id>           mark task <id> done");
    print("  tasks next                list tasks ready to start");
    print("  tasks list                list every task");
}

impl run_add(store: Store, args: list[str]) {
    if not args {
        print("add needs a title");
    } else {
        title = " ".join(args);
        task = store.add(title);
        print(f"added #{task.id}: {task.title}");
    }
}

impl run_depend(store: Store, args: list[str]) {
    if len(args) != 2 {
        print("depend needs two task ids: <id> <on>");
    } else {
        task_id = parse_id(args[0]);
        on_id = parse_id(args[1]);
        if task_id is None or on_id is None {
            print("ids must be numbers");
        } else {
            error = store.depend(task_id, on_id);
            if error is None {
                print(f"#{task_id} now depends on #{on_id}");
            } else {
                print(f"can't: {error}");
            }
        }
    }
}

impl run_done(store: Store, args: list[str]) {
    if len(args) != 1 {
        print("done needs one task id");
    } else {
        task_id = parse_id(args[0]);
        if task_id is None {
            print("id must be a number");
        } elif store.complete(task_id) {
            print(f"#{task_id} done");
        } else {
            print(f"no task #{task_id}");
        }
    }
}

impl run_next(store: Store) {
    ready = store.ready();
    if not ready {
        print("nothing ready: every task is done or waiting on another");
    } else {
        for t in ready {
            print(f"#{t.id}  {t.title}");
        }
    }
}

impl run_list(store: Store) {
    if not store.tasks {
        print("no tasks yet");
    } else {
        for t in store.tasks {
            mark = "x" if t.done else " ";
            line = f"[{mark}] #{t.id}  {t.title}";
            if t.deps {
                line += "  (needs " + ", ".join([f"#{d}" for d in t.deps]) + ")";
            }
            print(line);
        }
    }
}
