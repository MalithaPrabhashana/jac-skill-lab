import from core.models { Status }
import from core.store { orders, menu }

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
    for order in orders.values() {
        if order.status == Status.PAID {
            for name in order.dishes {
                counts[name] = counts.get(name, 0) + 1;
            }
        }
    }
    if not counts {
        return None;
    }
    best_name: str | None = None;
    best_count = -1;
    for name in sorted(counts.keys()) {
        count = counts[name];
        if count > best_count {
            best_count = count;
            best_name = name;
        }
    }
    return best_name;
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
