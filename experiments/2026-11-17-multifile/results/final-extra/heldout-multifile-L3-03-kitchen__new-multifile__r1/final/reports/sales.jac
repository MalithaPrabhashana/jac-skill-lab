import from core.models { Status }
import from core.store { orders, menu }

def revenue -> int {
    total: int = 0;
    for id in orders.keys() {
        order = orders[id];
        if (order.status == Status.PAID) {
            for name in order.dishes {
                total += menu[name].price;
            }
        }
    }
    return total;
}

def best_seller -> str | None {
    counts: dict[str, int] = {};
    for id in orders.keys() {
        order = orders[id];
        if (order.status == Status.PAID) {
            for name in order.dishes {
                if (name in counts) {
                    counts[name] = counts[name] + 1;
                } else {
                    counts[name] = 1;
                }
            }
        }
    }
    if (len(counts) == 0) {
        return None;
    }
    best: str | None = None;
    best_count: int = -1;
    for name in sorted(counts.keys()) {
        if (counts[name] > best_count) {
            best_count = counts[name];
            best = name;
        }
    }
    return best;
}

def table_bill(table: int) -> int {
    total: int = 0;
    for id in orders.keys() {
        order = orders[id];
        if (order.table == table and order.status != Status.PAID) {
            for name in order.dishes {
                total += menu[name].price;
            }
        }
    }
    return total;
}
