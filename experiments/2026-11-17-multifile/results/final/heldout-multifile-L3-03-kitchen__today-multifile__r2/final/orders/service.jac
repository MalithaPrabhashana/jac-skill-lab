import from core.models { Order, Status }
import from core.store { orders, menu, next_id }
import from menu { get_dish }

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("invalid table");
    }
    id = next_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def _get_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    return orders[order_id];
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = _get_order(order_id);
    if get_dish(dish_name) is None or order.status != Status.OPEN {
        raise ValueError("cannot add dish to order");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = _get_order(order_id);
    if order.status != Status.OPEN or len(order.dishes) == 0 {
        raise ValueError("order cannot be marked ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _get_order(order_id);
    total = 0;
    for name in order.dishes {
        total += menu[name].price;
    }
    return total;
}

def pay(order_id: int) -> int {
    order = _get_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order is not ready for payment");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    return _get_order(order_id).status;
}
