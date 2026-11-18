import from core.models { Order, Status }
import from core.store { orders, next_id }
import from menu.catalog { get_dish }

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table must be at least 1");
    }
    id: int = next_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def _require_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError(f"no such order: {order_id}");
    }
    return orders[order_id];
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order: Order = _require_order(order_id);
    if get_dish(dish_name) is None {
        raise ValueError(f"no such dish: {dish_name}");
    }
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order: Order = _require_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    if len(order.dishes) == 0 {
        raise ValueError("order has no dishes");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order: Order = _require_order(order_id);
    total: int = 0;
    for name in order.dishes {
        dish = get_dish(name);
        if dish is not None {
            total += dish.price;
        }
    }
    return total;
}

def pay(order_id: int) -> int {
    order: Order = _require_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order is not ready");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    order: Order = _require_order(order_id);
    return order.status;
}
