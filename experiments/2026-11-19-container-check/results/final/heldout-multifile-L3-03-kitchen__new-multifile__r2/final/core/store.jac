import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob _next_id: int = 1;

def reset() -> None {
    menu.clear();
    orders.clear();
    _next_id = 1;
}

def next_order_id() -> int {
    id: int = _next_id;
    _next_id = _next_id + 1;
    return id;
}
