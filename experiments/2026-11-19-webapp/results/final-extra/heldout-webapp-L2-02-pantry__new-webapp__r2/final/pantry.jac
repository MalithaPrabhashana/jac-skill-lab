node Item {
    has name: str,
        qty: int;
}

walker:pub AddItem {
    has name: str,
        qty: int;

    can run with entry {
        trimmed = self.name.strip().lower();
        if trimmed == "" or self.qty < 1 {
            return;
        }
        for it in [root -->][?:Item] {
            if it.name == trimmed {
                it.qty += self.qty;
                report it;
                return;
            }
        }
        new_item = root ++> Item(name=trimmed, qty=self.qty);
        report new_item;
    }
}

walker:pub ListItems {
    can run with entry {
        items = [root -->][?:Item];
        n = len(items);
        for i in range(n) {
            for j in range(0, n - i - 1) {
                if items[j].name > items[j + 1].name {
                    tmp = items[j];
                    items[j] = items[j + 1];
                    items[j + 1] = tmp;
                }
            }
        }
        for it in items {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str,
        qty: int = 1;

    can run with entry {
        if self.qty < 1 {
            report -1;
            return;
        }
        for it in [root -->][?:Item] {
            if jid(it) == self.item_id {
                it.qty -= self.qty;
                if it.qty <= 0 {
                    del it;
                    report 0;
                } else {
                    report it.qty;
                }
                return;
            }
        }
        report -1;
    }
}
