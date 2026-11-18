import from core.models { Status, Order }
import from core.store { orders, menu, next_order_id }
import from menu { get_dish }

def _require_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError(f"no such order: {order_id}");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table must be at least 1");
    }
    order_id = next_order_id();
    orders[order_id] = Order(id=order_id, table=table);
    return order_id;
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = _require_order(order_id);
    if get_dish(dish_name) is None {
        raise ValueError(f"dish not on menu: {dish_name}");
    }
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = _require_order(order_id);
    if order.status != Status.OPEN or not order.dishes {
        raise ValueError("order is not open or has no dishes");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _require_order(order_id);
    return sum([menu[name].price for name in order.dishes]);
}

def pay(order_id: int) -> int {
    order = _require_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order is not ready");
    }
    total = order_total(order_id);
    order.status = Status.PAID;
    return total;
}

def order_status(order_id: int) -> Status {
    order = _require_order(order_id);
    return order.status;
}
