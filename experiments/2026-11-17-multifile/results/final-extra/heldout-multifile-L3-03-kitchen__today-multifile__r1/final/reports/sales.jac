import from core.models { Status }
import from core.store { orders }
import from menu.catalog { get_dish }

def revenue() -> int {
    total: int = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            for name in order.dishes {
                dish = get_dish(name);
                if dish is not None {
                    total += dish.price;
                }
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
    best_name: str | None = None;
    best_count: int = -1;
    for name in sorted(counts.keys()) {
        count: int = counts[name];
        if count > best_count {
            best_count = count;
            best_name = name;
        }
    }
    return best_name;
}

def table_bill(table: int) -> int {
    total: int = 0;
    for order in orders.values() {
        if order.table == table and order.status != Status.PAID {
            for name in order.dishes {
                dish = get_dish(name);
                if dish is not None {
                    total += dish.price;
                }
            }
        }
    }
    return total;
}
