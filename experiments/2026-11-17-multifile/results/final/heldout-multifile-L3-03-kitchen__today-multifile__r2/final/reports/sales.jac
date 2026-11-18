import from core.models { Status }
import from core.store { orders, menu }

def revenue -> int {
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

def best_seller -> str | None {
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
    best_count = 0;
    for name in sorted(counts.keys()) {
        count = counts[name];
        if count > best_count {
            best = name;
            best_count = count;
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
