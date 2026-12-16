import sys;
import os;

with entry {
    path = os.path.expanduser("~/.jac_tasks.json");
    board = load(path);
    args = sys.argv[1:];
    if not args {
        args = ["help"];
    }
    cmd = args[0];

    if cmd in ["help", "-h", "--help"] {
        print("usage:");
        print("  tasks add <title>          add a new task");
        print("  tasks depend <id> <on>     make task <id> depend on task <on>");
        print("  tasks done <id>            mark task <id> done");
        print("  tasks ready                tasks with no undone dependencies");
        print("  tasks list                 every task, with its status and dependencies");
    } else {
        changed = False;
        try {
            if cmd == "add" {
                if len(args) < 2 {
                    raise ValueError("usage: add <title>");
                }
                title = " ".join(args[1:]);
                t = board.add(title);
                print(f"added #{t.id}: {t.title}");
                changed = True;
            } elif cmd == "depend" {
                if len(args) != 3 {
                    raise ValueError("usage: depend <id> <on>");
                }
                board.depend(int(args[1]), int(args[2]));
                print(f"#{args[1]} now depends on #{args[2]}");
                changed = True;
            } elif cmd == "done" {
                if len(args) != 2 {
                    raise ValueError("usage: done <id>");
                }
                board.complete(int(args[1]));
                print(f"#{args[1]} done");
                changed = True;
            } elif cmd == "ready" {
                for t in board.ready() {
                    print(f"#{t.id} {t.title}");
                }
            } elif cmd == "list" {
                for t in board.all_tasks() {
                    mark = "x" if t.done else " ";
                    needs = ", ".join([f"#{d}" for d in t.deps]);
                    tail = f" (needs {needs})" if t.deps else "";
                    print(f"[{mark}] #{t.id} {t.title}{tail}");
                }
            } else {
                raise ValueError(f"unknown command '{cmd}'; try 'tasks help'");
            }
        } except ValueError as e {
            print(f"error: {e}");
            sys.exit(1);
        }
        if changed {
            save(path, board);
        }
    }
}
