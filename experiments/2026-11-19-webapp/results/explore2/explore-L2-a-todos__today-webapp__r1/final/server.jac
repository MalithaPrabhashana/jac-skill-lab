"""todos - Server-Side Data Layer.

To-dos are stored as `Todo` nodes on each signed-in user's own graph.
Every endpoint below is `:protect`, so it requires a logged-in caller and
runs against that caller's own isolated root - each user sees and changes
only their own to-dos.
"""

node Todo {
    has title: str,
        done: bool = False;
}

def:protect list_todos -> list[Todo] {
    return [root -->][?:Todo];
}

def:protect add_todo(title: str) -> Todo | None {
    clean = title.strip();
    if not clean {
        return None;
    }
    return root ++> Todo(title=clean);
}

def:protect toggle_todo(id: str) -> Todo | None {
    for t in [root -->][?:Todo] {
        if jid(t) == id {
            t.done = not t.done;
            return t;
        }
    }
    return None;
}

def:protect delete_todo(id: str) -> bool {
    for t in [root -->][?:Todo] {
        if jid(t) == id {
            del t;
            return True;
        }
    }
    return False;
}
