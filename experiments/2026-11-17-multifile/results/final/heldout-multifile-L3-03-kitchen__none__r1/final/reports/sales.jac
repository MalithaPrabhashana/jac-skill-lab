import from core.models { Status }
import from core.store { menu, orders }

def revenue() -> int {
    total = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            for name in order.dishes {
                total += menu[name].price;
            }
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.PAID {
            for name in order.dishes {
                counts[name] = counts.get(name, 0) + 1;
            }
        }
    }
    if len(counts) == 0 {
        return None;
    }
    best: str | None = None;
    best_count = -1;
    for name in sorted(counts.keys()) {
        if counts[name] > best_count {
            best_count = counts[name];
            best = name;
        }
    }
    return best;
}

def table_bill(table: int) -> int {
    total = 0;
    for order in orders.values() {
        if order.table == table and order.status != Status.PAID {
            for name in order.dishes {
                total += menu[name].price;
            }
        }
    }
    return total;
}
