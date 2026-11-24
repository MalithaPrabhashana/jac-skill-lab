import from core.models { Order, Status }
import from core.store { orders, next_order_id }
import from menu.catalog { get_dish }

def _get_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("invalid table");
    }
    id: int = next_order_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def add_to_order(order_id: int, dish_name: str) {
    order: Order = _get_order(order_id);
    if get_dish(dish_name) is None or order.status != Status.OPEN {
        raise ValueError("cannot add dish to order");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) {
    order: Order = _get_order(order_id);
    if order.status != Status.OPEN or len(order.dishes) == 0 {
        raise ValueError("order cannot be marked ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order: Order = _get_order(order_id);
    total: int = 0;
    for dish_name in order.dishes {
        dish = get_dish(dish_name);
        if dish is not None {
            total += dish.price;
        }
    }
    return total;
}

def pay(order_id: int) -> int {
    order: Order = _get_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order is not ready for payment");
    }
    total: int = order_total(order_id);
    order.status = Status.PAID;
    return total;
}

def order_status(order_id: int) -> Status {
    order: Order = _get_order(order_id);
    return order.status;
}
