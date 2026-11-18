import from core.models { Dish, Order }

glob menu: dict[str, Dish] = {};
glob orders: dict[int, Order] = {};

def reset {
    menu.clear();
    orders.clear();
}
