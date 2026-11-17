"""The one copy of the kitchen's state, shared by every module."""

import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob last_id: int = 0;

def next_order_id() -> int {
    last_id += 1;
    return last_id;
}

def reset() -> None {
    menu.clear();
    orders.clear();
    last_id = 0;
}
