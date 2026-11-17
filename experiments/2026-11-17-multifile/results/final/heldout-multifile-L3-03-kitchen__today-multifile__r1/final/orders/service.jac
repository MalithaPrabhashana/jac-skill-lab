import from core.models { Order, Status }
import from core.store { orders, take_order_id }
import from menu.catalog { get_dish }

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table must be at least 1");
    }
    id = take_order_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def get_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError(f"no such order: {order_id}");
    }
    return orders[order_id];
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = get_order(order_id);
    dish = get_dish(dish_name);
    if dish is None {
        raise ValueError(f"no such dish on menu: {dish_name}");
    }
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = get_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    if len(order.dishes) == 0 {
        raise ValueError("order has no dishes");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = get_order(order_id);
    total = 0;
    for name in order.dishes {
        dish = get_dish(name);
        if dish is not None {
            total += dish.price;
        }
    }
    return total;
}

def pay(order_id: int) -> int {
    order = get_order(order_id);
    if order.status != Status.READY {
        raise ValueError("order is not ready");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    return get_order(order_id).status;
}
