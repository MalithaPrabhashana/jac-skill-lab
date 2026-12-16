import sys;
import os;

def data_path -> str;
def parse_id(s: str) -> int | None;
def print_usage;
def run_add(store: Store, args: list[str]);
def run_depend(store: Store, args: list[str]);
def run_done(store: Store, args: list[str]);
def run_next(store: Store);
def run_list(store: Store);

with entry:__main__ {
    path = data_path();
    argv = sys.argv[1:];
    if not argv {
        print_usage();
    } else {
        store = Store.load(path);
        cmd = argv[0];
        rest = argv[1:];
        switch cmd {
            case "add":
                run_add(store, rest);
                break;
            case "depend":
                run_depend(store, rest);
                break;
            case "done":
                run_done(store, rest);
                break;
            case "next":
                run_next(store);
                break;
            case "list":
                run_list(store);
                break;
            default:
                print_usage();
        }
        store.save(path);
    }
}
