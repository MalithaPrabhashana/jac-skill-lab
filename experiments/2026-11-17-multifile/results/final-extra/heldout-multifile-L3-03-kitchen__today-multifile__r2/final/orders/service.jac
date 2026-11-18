import from core.models { Order, Status }
import from core.store { orders, next_id }
import from menu.catalog { get_dish }

def _get_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError(f"no such order: {order_id}");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table must be at least 1");
    }
    order_id = next_id();
    orders[order_id] = Order(id=order_id, table=table);
    return order_id;
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = _get_order(order_id);
    if get_dish(dish_name) is None {
        raise ValueError(f"dish not on menu: {dish_name}");
    }
    if order.status != Status.OPEN {
        raise ValueError(f"order is not open: {order_id}");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = _get_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError(f"order is not open: {order_id}");
    }
    if len(order.dishes) == 0 {
        raise ValueError(f"order has no dishes: {order_id}");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _get_order(order_id);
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
    order = _get_order(order_id);
    if order.status != Status.READY {
        raise ValueError(f"order is not ready: {order_id}");
    }
    total = order_total(order_id);
    order.status = Status.PAID;
    return total;
}

def order_status(order_id: int) -> Status {
    order = _get_order(order_id);
    return order.status;
}
