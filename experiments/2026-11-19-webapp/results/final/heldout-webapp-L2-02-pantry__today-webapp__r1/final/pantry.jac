node Item {
    has name: str;
    has qty: int;
}

walker:pub AddItem {
    has name: str;
    has qty: int;

    can add with Root entry {
        trimmed = self.name.strip().lower();
        if len(trimmed) == 0 or self.qty < 1 {
            return;
        }
        existing = [root -->][?:Item][?name == trimmed];
        if len(existing) > 0 {
            item = existing[0];
            item.qty = item.qty + self.qty;
            report item;
        } else {
            item = root ++> Item(name=trimmed, qty=self.qty);
            report item;
        }
    }
}

walker:pub ListItems {
    can list with Root entry {
        items = [root -->][?:Item];
        items.sort(key=lambda (i: Item) { i.name; });
        for item in items {
            report item;
        }
    }
}

walker:pub UseItem {
    has item_id: str;
    has qty: int = 1;

    can use with Root entry {
        if self.qty < 1 {
            report -1;
            return;
        }
        for item in [root -->][?:Item] {
            if jid(item) == self.item_id {
                remaining = item.qty - self.qty;
                if remaining <= 0 {
                    del item;
                    report 0;
                } else {
                    item.qty = remaining;
                    report remaining;
                }
                return;
            }
        }
        report -1;
    }
}
