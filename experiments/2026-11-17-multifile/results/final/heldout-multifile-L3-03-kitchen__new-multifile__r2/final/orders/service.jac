import from core.models { Status, Order }
import from core.store { orders, next_order_id }
import from menu { get_dish }

def _get_order(order_id: int) -> Order {
    if (order_id not in orders) {
        raise ValueError("no such order");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if (table < 1) {
        raise ValueError("invalid table");
    }
    id = next_order_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def add_to_order(order_id: int, dish_name: str) {
    order = _get_order(order_id);
    dish = get_dish(dish_name);
    if (dish is None or order.status != Status.OPEN) {
        raise ValueError("cannot add dish");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) {
    order = _get_order(order_id);
    if (order.status != Status.OPEN or len(order.dishes) == 0) {
        raise ValueError("cannot mark ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _get_order(order_id);
    total = 0;
    for name in order.dishes {
        dish = get_dish(name);
        if (dish is None) {
            continue;
        }
        total += dish.price;
    }
    return total;
}

def pay(order_id: int) -> int {
    order = _get_order(order_id);
    if (order.status != Status.READY) {
        raise ValueError("cannot pay");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    order = _get_order(order_id);
    return order.status;
}
