import from core.models { Order, Status }
import from core.store { menu, orders }

def _require_order(order_id: int) -> Order {
    order = orders.get(order_id);
    if order is None {
        raise ValueError(f"no such order: {order_id}");
    }
    return order;
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table must be at least 1");
    }
    order_id = (max(orders.keys()) + 1) if orders else 1;
    orders[order_id] = Order(id=order_id, table=table);
    return order_id;
}

def add_to_order(order_id: int, dish_name: str) {
    order = _require_order(order_id);
    if dish_name not in menu {
        raise ValueError(f"no such dish: {dish_name}");
    }
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) {
    order = _require_order(order_id);
    if order.status != Status.OPEN or not order.dishes {
        raise ValueError("order must be open and have dishes to mark ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _require_order(order_id);
    return sum(menu[name].price for name in order.dishes);
}

def pay(order_id: int) -> int {
    order = _require_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order must be ready to pay");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    order = _require_order(order_id);
    return order.status;
}
