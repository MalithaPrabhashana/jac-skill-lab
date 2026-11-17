import from core.models { Status, Order }
import from core.store { menu, orders }

def revenue() -> int {
    total: int = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            for dish_name in order.dishes {
                total = total + menu[dish_name].price;
            }
        }
    }
    return total;
}

def best_seller() -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.PAID {
            for dish_name in order.dishes {
                if dish_name in counts {
                    counts[dish_name] = counts[dish_name] + 1;
                } else {
                    counts[dish_name] = 1;
                }
            }
        }
    }
    if len(counts) == 0 {
        return None;
    }
    best: str | None = None;
    best_count: int = -1;
    for name in sorted(counts.keys()) {
        if counts[name] > best_count {
            best_count = counts[name];
            best = name;
        }
    }
    return best;
}

def table_bill(table: int) -> int {
    total: int = 0;
    for order in orders.values() {
        if (order.table == table) and (order.status != Status.PAID) {
            for dish_name in order.dishes {
                total = total + menu[dish_name].price;
            }
        }
    }
    return total;
}
