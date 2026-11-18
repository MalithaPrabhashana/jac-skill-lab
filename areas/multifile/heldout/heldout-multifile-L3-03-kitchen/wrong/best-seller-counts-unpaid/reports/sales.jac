"""Sales figures read from the shared store."""

import from core.models { Status }
import from core.store { menu, orders }

def revenue() -> int {
    total = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            total += sum([menu[name].price for name in order.dishes]);
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    paid = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            paid += 1;
        }
        for name in order.dishes {
            counts[name] = counts.get(name, 0) + 1;
        }
    }
    if paid == 0 {
        return None;
    }
    top = max(counts.values());
    return sorted([name for (name, n) in counts.items() if n == top])[0];
}

def table_bill(table: int) -> int {
    total = 0;
    for order in orders.values() {
        if order.table == table and order.status != Status.PAID {
            total += sum([menu[name].price for name in order.dishes]);
        }
    }
    return total;
}
