import from core.models { Status }
import from core.store { orders }
import from orders { order_total }

def revenue() -> int {
    total = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            total += order_total(order.id);
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.PAID {
            for name in order.dishes {
                if name in counts {
                    counts[name] = counts[name] + 1;
                } else {
                    counts[name] = 1;
                }
            }
        }
    }
    if len(counts) == 0 {
        return None;
    }
    names = sorted(counts.keys());
    best = names[0];
    best_count = counts[best];
    for name in names {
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
            total += order_total(order.id);
        }
    }
    return total;
}
