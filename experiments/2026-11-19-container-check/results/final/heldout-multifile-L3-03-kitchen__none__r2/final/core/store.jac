import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {},
     orders: dict[int, Order] = {},
     _next_id: list[int] = [1];

def reset {
    menu.clear();
    orders.clear();
    _next_id[0] = 1;
}

def next_order_id -> int {
    id: int = _next_id[0];
    _next_id[0] = id + 1;
    return id;
}
