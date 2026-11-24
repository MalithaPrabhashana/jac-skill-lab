"""Pantry server API: items with quantities, stored on the user's root."""

node Item {
    has name: str;
    has qty: int;
}

walker:pub AddItem {
    has name: str;
    has qty: int;
    has reports: list[Item] = [];

    can add with Root entry {
        trimmed = self.name.strip().lower();
        if len(trimmed) > 0 and self.qty >= 1 {
            target: Item | None = None;
            for it in [root -->][?:Item] {
                if it.name == trimmed {
                    target = it;
                }
            }
            if target is not None {
                target.qty += self.qty;
                report target;
            } else {
                new_item = (root ++> Item(name=trimmed, qty=self.qty)) as Item;
                report new_item;
            }
        }
    }
}

walker:pub ListItems {
    has reports: list[Item] = [];

    can list_all with Root entry {
        items = [root -->][?:Item];
        items.sort(key=lambda (it: Item) { it.name; });
        for it in items {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str;
    has qty: int = 1;
    has reports: list[int] = [];

    can use_qty with Root entry {
        if self.qty < 1 {
            report -1;
        } else {
            target: Item | None = None;
            for it in [root -->][?:Item] {
                if jid(it) == self.item_id {
                    target = it;
                }
            }
            if target is not None {
                remaining = target.qty - self.qty;
                if remaining <= 0 {
                    del target;
                    report 0;
                } else {
                    target.qty = remaining;
                    report remaining;
                }
            } else {
                report -1;
            }
        }
    }
}
