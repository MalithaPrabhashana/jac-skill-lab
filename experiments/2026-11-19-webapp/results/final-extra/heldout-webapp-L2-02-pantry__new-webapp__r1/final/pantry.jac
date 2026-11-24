node Item {
    has name: str;
    has qty: int;
}

walker:pub AddItem {
    has name: str;
    has qty: int;

    can start with Root entry {
        nm = self.name.strip().lower();
        if nm == "" or self.qty < 1 {
            return;
        }
        found: Item | None = None;
        for it in [root -->][?:Item] {
            if it.name == nm {
                found = it;
                break;
            }
        }
        if found {
            found.qty += self.qty;
            report found;
        } else {
            newItem = root ++> Item(name=nm, qty=self.qty);
            report newItem;
        }
    }
}

walker:pub ListItems {
    can start with Root entry {
        its = [root -->][?:Item];
        its = sorted(its, key=lambda (i: Item) -> str { i.name; });
        for it in its {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str;
    has qty: int = 1;

    can start with Root entry {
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
