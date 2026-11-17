"""The single shared state for the kitchen order system."""

import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob _next_order_id: int = 1;

def reset {
    menu.clear();
    orders.clear();
    _next_order_id = 1;
}

def next_order_id -> int {
    id = _next_order_id;
    _next_order_id = _next_order_id + 1;
    return id;
}
