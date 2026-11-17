import from core.models { Order, Status }
import from core.store { menu, orders }
import from core.store { take_next_id }

def require_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError("no such order");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("invalid table");
    }
    id = take_next_id();
    orders[id] = Order(id=id, table=table);
    return id;
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = require_order(order_id);
    if dish_name not in menu or order.status != Status.OPEN {
        raise ValueError("cannot add dish");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = require_order(order_id);
    if order.status != Status.OPEN or len(order.dishes) == 0 {
        raise ValueError("cannot mark ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = require_order(order_id);
    total = 0;
    for name in order.dishes {
        total += menu[name].price;
    }
    return total;
}

def pay(order_id: int) -> int {
    order = require_order(order_id);
    if order.status != Status.READY {
        raise ValueError("cannot pay");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    order = require_order(order_id);
    return order.status;
}
