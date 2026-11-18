"""Order lifecycle: open, add dishes, mark ready, pay."""

import from core.models { Order, Status }
import from core.store { orders, next_order_id }
import from menu { get_dish }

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
    id = next_order_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def add_to_order(order_id: int, dish_name: str) {
    order = _get_order(order_id);
    if get_dish(dish_name) is None {
        raise ValueError(f"dish '{dish_name}' is not on the menu");
    }
    if order.status != Status.OPEN {
        raise ValueError(f"order {order_id} is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) {
    order = _get_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError(f"order {order_id} is not open");
    }
    if not order.dishes {
        raise ValueError(f"order {order_id} has no dishes");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = _get_order(order_id);
    total = 0;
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
        raise ValueError(f"order {order_id} is not ready");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    return _get_order(order_id).status;
}
