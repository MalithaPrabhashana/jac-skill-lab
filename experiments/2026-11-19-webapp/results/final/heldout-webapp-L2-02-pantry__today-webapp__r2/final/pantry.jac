"""pantry - Server-Side Data Layer.

Items are stored as `Item` nodes attached to `root`, so they persist across
restarts. There is only ever one `Item` per name.
"""

node Item {
    has name: str,
        qty: int;
}

walker:pub AddItem {
    """Add qty of a named item, or create it if it doesn't exist yet."""
    has name: str,
        qty: int,
        reports: list[Item] = [];

    can add with Root entry {
        trimmed = self.name.strip().lower();
        if not trimmed or self.qty < 1 {
            return;
        }
        for i in [root-->][?:Item] {
            if i.name == trimmed {
                i.qty = i.qty + self.qty;
                report i;
                return;
            }
        }
        report root ++> Item(name=trimmed, qty=self.qty);
    }
}

walker:pub ListItems {
    """Report every item attached to root, sorted by name a to z."""
    has reports: list[Item] = [];

    can collect with Root entry {
        items = [root-->][?:Item];
        items.sort(key=lambda (i: Item) { i.name; });
        for i in items {
            report i;
        }
    }
}

walker:pub UseItem {
    """Take qty away from the item, deleting it if that empties it."""
    has item_id: str,
        qty: int = 1,
        reports: list[int] = [];

    can use with Root entry {
        if self.qty < 1 {
            report -1;
            return;
        }
        for i in [root-->][?:Item] {
            if jid(i) == self.item_id {
                remaining = i.qty - self.qty;
                if remaining <= 0 {
                    del i;
                    report 0;
                } else {
                    i.qty = remaining;
                    report remaining;
                }
                return;
            }
        }
        report -1;
    }
}
