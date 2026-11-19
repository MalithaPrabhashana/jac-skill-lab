node Item {
    has name: str,
        qty: int;
}

walker:pub AddItem {
    has name: str,
        qty: int;

    can start with Root entry {
        trimmed = self.name.strip().lower();
        if not trimmed or self.qty < 1 {
            return;
        }
        existing: Item | None = None;
        for it in [root -->][?:Item] {
            if it.name == trimmed {
                existing = it;
                break;
            }
        }
        if existing is not None {
            existing.qty += self.qty;
            report existing;
        } else {
            made = root ++> Item(name=trimmed, qty=self.qty);
            report made;
        }
    }
}

walker:pub ListItems {
    can start with Root entry {
        items = [root -->][?:Item];
        n = len(items);
        for i in range(1, n) {
            key = items[i];
            j = i - 1;
            while j >= 0 and items[j].name > key.name {
                items[j + 1] = items[j];
                j -= 1;
            }
            items[j + 1] = key;
        }
        for it in items {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str,
        qty: int = 1;

    can start with Root entry {
        if self.qty < 1 {
            report -1;
            return;
        }
        target: Item | None = None;
        for it in [root -->][?:Item] {
            if jid(it) == self.item_id {
                target = it;
                break;
            }
        }
        if target is None {
            report -1;
            return;
        }
        target.qty -= self.qty;
        if target.qty <= 0 {
            del target;
            report 0;
        } else {
            report target.qty;
        }
    }
}
