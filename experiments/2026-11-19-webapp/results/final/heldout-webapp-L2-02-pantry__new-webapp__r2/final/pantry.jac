node Item {
    has name: str,
        qty: int;
}

walker:pub AddItem {
    has name: str,
        qty: int,
        is_fresh: bool = False;

    can start with Root entry {
        nm = self.name.strip().lower();
        if nm == "" or self.qty < 1 {
            return;
        }
        self.name = nm;
        for it in [-->][?:Item] {
            if it.name == nm {
                visit it;
                return;
            }
        }
        self.is_fresh = True;
        new_item = here ++> Item(name=nm, qty=self.qty);
        visit new_item;
    }

    can apply with Item entry {
        if not self.is_fresh {
            here.qty += self.qty;
        }
        report here;
    }
}

walker:pub ListItems {
    can start with Root entry {
        items = [-->][?:Item];
        pairs = sorted([(it.name, it) for it in items]);
        visit [p[1] for p in pairs];
    }

    can each with Item entry {
        report here;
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
        for it in [-->][?:Item] {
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
