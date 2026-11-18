import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};
glob next_id: int = 1;

def reset() -> None {
    for key in list(menu.keys()) {
        menu.pop(key);
    }
    for key in list(orders.keys()) {
        orders.pop(key);
    }
    next_id = 1;
}

def take_next_id() -> int {
    id = next_id;
    next_id += 1;
    return id;
}
