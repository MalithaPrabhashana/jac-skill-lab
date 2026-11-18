"""Sales reports derived from paid and open orders."""

import from core.models { Status }
import from core.store { orders }
import from menu { get_dish }

def revenue -> int {
    total = 0;
    for order in orders.values() {
        if order.status == Status.PAID {
            for dish_name in order.dishes {
                dish = get_dish(dish_name);
                if dish is not None {
                    total += dish.price;
                }
            }
        }
    }
    return total;
}

def best_seller -> str | None {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.PAID {
            for dish_name in order.dishes {
                counts[dish_name] = counts.get(dish_name, 0) + 1;
            }
        }
    }
    if not counts {
        return None;
    }
    best_name: str | None = None;
    best_count = -1;
    for name in sorted(counts.keys()) {
        if counts[name] > best_count {
            best_count = counts[name];
            best_name = name;
        }
    }
    return best_name;
}

def table_bill(table: int) -> int {
    total = 0;
    for order in orders.values() {
        if order.table == table and order.status != Status.PAID {
            for dish_name in order.dishes {
                dish = get_dish(dish_name);
                if dish is not None {
                    total += dish.price;
                }
            }
        }
    }
    return total;
}
