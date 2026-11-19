"""Pantry server API: items on the graph, managed by walkers."""

node Item {
    has name: str,
        qty: int;
}

def find_item(item_id: str) -> Item | None {
    for it in [root -->][?:Item] {
        if jid(it) == item_id {
            return it;
        }
    }
    return None;
}

walker:pub AddItem {
    has name: str,
        qty: int,
        reports: list[Item] = [];

    can add with Root entry {
        key = self.name.strip().lower();
        if key == "" or self.qty < 1 {
            return;
        }
        for it in [root -->][?:Item] {
            if it.name == key {
                it.qty += self.qty;
                report it;
                return;
            }
        }
        report root ++> Item(name=key, qty=self.qty);
    }
}

walker:pub ListItems {
    has reports: list[Item] = [];

    can collect with Root entry {
        items = [root -->][?:Item];
        for it in sorted(items, key=lambda (i: Item) -> str { i.name; }) {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str,
        qty: int = 1,
        reports: list[int] = [];

    can use with Root entry {
        it = find_item(self.item_id);
        if it is None or self.qty < 1 {
            report -1;
            return;
        }
        left = it.qty - self.qty;
        if left <= 0 {
            del it;
            report 0;
            return;
        }
        it.qty = left;
        report left;
    }
}
