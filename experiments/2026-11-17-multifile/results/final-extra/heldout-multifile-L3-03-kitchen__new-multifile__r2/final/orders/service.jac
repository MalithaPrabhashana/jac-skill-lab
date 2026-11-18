import from core.models { Order, Status }
import from core.store { menu, orders, next_order_id }

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("invalid table");
    }
    id: int = next_order_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def add_to_order(order_id: int, dish_name: str) -> None {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    if dish_name not in menu {
        raise ValueError("no such dish");
    }
    order: Order = orders[order_id];
    if order.status != Status.OPEN {
        raise ValueError("order is not open");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    order: Order = orders[order_id];
    if (order.status != Status.OPEN) or (len(order.dishes) == 0) {
        raise ValueError("order cannot be marked ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    order: Order = orders[order_id];
    total: int = 0;
    for dish_name in order.dishes {
        total += menu[dish_name].price;
    }
    return total;
}

def pay(order_id: int) -> int {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    order: Order = orders[order_id];
    if order.status != Status.READY {
        raise ValueError("order is not ready");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    return orders[order_id].status;
}
