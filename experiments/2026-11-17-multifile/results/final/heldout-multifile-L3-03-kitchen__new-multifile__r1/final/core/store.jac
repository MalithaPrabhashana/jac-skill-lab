import from .models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob next_order_id: int = 1;

def reset() -> None {
    menu.clear();
    orders.clear();
    next_order_id = 1;
}

def next_id() -> int {
    id: int = next_order_id;
    next_order_id = next_order_id + 1;
    return id;
}
