import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob _next_order_id: int = 1;

def reset() -> None {
    menu.clear();
    orders.clear();
    _next_order_id = 1;
}

def next_order_id() -> int {
    assigned = _next_order_id;
    _next_order_id = _next_order_id + 1;
    return assigned;
}
