"""Todo App - Server-Side Data Layer.

To-dos are stored as `Todo` nodes on the graph. The walkers below are
`:protect`, so every call requires a logged-in user and runs against that
user's own isolated `root` -- nobody can see or change another user's
to-dos.
"""

import uuid;

node Todo {
    has id: str,
        title: str,
        done: bool = False;
}

walker:protect ListTodos {
    """Report every to-do belonging to the current user."""
    has reports: list[Todo] = [];

    can collect with Root entry {
        visit [-->];
    }

    can gather with Todo entry {
        report here;
    }
}

walker:protect AddTodo {
    """Create a new to-do and report it."""
    has title: str,
        reports: list[Todo] = [];

    can add with Root entry {
        report here ++> Todo(id=uuid.uuid4().hex, title=self.title);
    }
}

walker:protect ToggleTodo {
    """Flip a to-do's done state and report the updated node."""
    has id: str,
        reports: list[Todo] = [];

    can find with Root entry {
        for todo in [-->] {
            if todo.id == self.id {
                visit todo;
            }
        }
    }

    can toggle with Todo entry {
        here.done = not here.done;
        report here;
    }
}

walker:protect DeleteTodo {
    """Remove a to-do by id."""
    has id: str;

    can find with Root entry {
        for todo in [-->] {
            if todo.id == self.id {
                visit todo;
            }
        }
    }

    can remove with Todo entry {
        del here;
        report {"deleted": True, "id": self.id};
    }
}
