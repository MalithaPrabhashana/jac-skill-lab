"""shopping - Server-Side Data Layer.

Items are stored as `Item` nodes on the graph and persist across restarts.
The walkers below are the API the client calls with `root spawn`.

They are `:pub`, so they need no login: `root` is the shared global graph and
every visitor reads and writes the same shopping list.
"""

import uuid;

node Item {
    has name: str,
        id: str;
}

walker:pub AddItem {
    """Append a new item and report the created node."""
    has name: str,
        reports: list[Item] = [];

    can add with Root entry {
        report here ++> Item(name=self.name, id=str(uuid.uuid4()));
    }
}

walker:pub ListItems {
    """Report every item on the shopping list, one report per node."""
    has reports: list[Item] = [];

    can collect with Root entry {
        visit [-->];
    }

    can gather with Item entry {
        report here;
    }
}

walker:pub RemoveItem {
    """Delete the item with the given id."""
    has id: str;

    can remove with Root entry {
        for item in [-->] {
            if item.id == self.id {
                del item;
            }
        }
    }
}
