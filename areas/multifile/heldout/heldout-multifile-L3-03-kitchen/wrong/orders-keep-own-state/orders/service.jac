"""Order lifecycle: OPEN -> READY -> PAID."""

import from core.models { Order, Status }
import from core.store { menu }

glob orders: dict[int, Order] = {};
glob last_id: int = 0;

def next_order_id() -> int {
    last_id += 1;
    return last_id;
}

def find_order(order_id: int) -> Order {
    if order_id not in orders {
        raise ValueError(f"no order {order_id}");
    }
    return orders[order_id];
}

def open_order(table: int) -> int {
    if table < 1 {
        raise ValueError("table numbers start at 1");
    }
    oid = next_order_id();
    orders[oid] = Order(id=oid, table=table);
    return oid;
}

def add_to_order(order_id: int, dish_name: str) -> None {
    order = find_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError("order is no longer open");
    }
    if dish_name not in menu {
        raise ValueError(f"{dish_name} is not on the menu");
    }
    order.dishes.append(dish_name);
}

def mark_ready(order_id: int) -> None {
    order = find_order(order_id);
    if order.status != Status.OPEN {
        raise ValueError("only open orders can be marked ready");
    }
    if len(order.dishes) == 0 {
        raise ValueError("an empty order cannot be ready");
    }
    order.status = Status.READY;
}

def order_total(order_id: int) -> int {
    order = find_order(order_id);
    return sum([menu[name].price for name in order.dishes]);
}

def pay(order_id: int) -> int {
    order = find_order(order_id);
    if order.status != Status.READY {
        raise ValueError("only ready orders can be paid");
    }
    order.status = Status.PAID;
    return order_total(order_id);
}

def order_status(order_id: int) -> Status {
    return find_order(order_id).status;
}
