"""Pantry - server-side data layer.

Items are stored as `Item` nodes attached to `root`, so they persist across
restarts. The walkers below are the API the client calls with `root spawn`.
"""

node Item {
    has name: str,
        qty: int;
}

walker:pub AddItem {
    has name: str,
        qty: int,
        reports: list[Item] = [];

    can add with Root entry {
        clean_name = self.name.strip().lower();
        if clean_name and self.qty >= 1 {
            found = False;
            for it in [root -->][?:Item] {
                if it.name == clean_name {
                    it.qty = it.qty + self.qty;
                    report it;
                    found = True;
                }
            }
            if not found {
                report root ++> Item(name=clean_name, qty=self.qty);
            }
        }
    }
}

walker:pub ListItems {
    has reports: list[Item] = [];

    can gather with Root entry {
        all_items = [root -->][?:Item];
        all_items.sort(key=lambda (i: Item) { i.name; });
        for it in all_items {
            report it;
        }
    }
}

walker:pub UseItem {
    has item_id: str,
        qty: int = 1,
        reports: list[int] = [];

    can use with Root entry {
        if self.qty < 1 {
            report -1;
        } else {
            found = False;
            for it in [root -->][?:Item] {
                if jid(it) == self.item_id {
                    found = True;
                    left = it.qty - self.qty;
                    if left <= 0 {
                        del it;
                        report 0;
                    } else {
                        it.qty = left;
                        report left;
                    }
                }
            }
            if not found {
                report -1;
            }
        }
    }
}
