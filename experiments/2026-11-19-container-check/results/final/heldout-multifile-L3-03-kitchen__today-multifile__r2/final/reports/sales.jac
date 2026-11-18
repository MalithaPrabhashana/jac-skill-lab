import from core.models { Status }
import from core.store { menu, orders }

def revenue() -> int {
    total: int = 0;
    for order in orders.values() {
        if order.status != Status.PAID {
            continue;
        }
        for dish_name in order.dishes {
            total += menu[dish_name].price;
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.PAID {
            continue;
        }
        for dish_name in order.dishes {
            counts[dish_name] = counts.get(dish_name, 0) + 1;
        }
    }
    if len(counts) == 0 {
        return None;
    }
    best: str | None = None;
    best_count: int = -1;
    for name in sorted(counts.keys()) {
        count = counts[name];
        if count > best_count {
            best_count = count;
            best = name;
        }
    }
    return best;
}

def table_bill(table: int) -> int {
    total: int = 0;
    for order in orders.values() {
        if order.table != table or order.status == Status.PAID {
            continue;
        }
        for dish_name in order.dishes {
            total += menu[dish_name].price;
        }
    }
    return total;
}
