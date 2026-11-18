import from core.models { Status }
import from core.store { orders }
import from menu { get_dish }

def revenue() -> int {
    total = 0;
    for order in orders.values() {
        if (order.status == Status.PAID) {
            for name in order.dishes {
                dish = get_dish(name);
                if (dish is None) {
                    continue;
                }
                total += dish.price;
            }
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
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
    best_count = -1;
    for name in sorted(counts.keys()) {
        c = counts[name];
        if (c > best_count) {
            best_count = c;
            best = name;
        }
    }
    return best;
}

def table_bill(table: int) -> int {
    total = 0;
    for order in orders.values() {
        if (order.table == table and order.status != Status.PAID) {
            for name in order.dishes {
                dish = get_dish(name);
                if (dish is None) {
                    continue;
                }
                total += dish.price;
            }
        }
    }
    return total;
}
