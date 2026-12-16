# expect: W3040
node Task {
    has owner: str = "";
}

def mine(tasks: list[Task], owner: str) -> int {
    return len(tasks[?:Task, owner == owner]);
}

with entry {
    print(mine([Task(owner="a")], "a"));
}
