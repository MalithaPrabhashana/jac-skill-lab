"""Menu management."""

import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if name == "" {
        raise ValueError("dish needs a name");
    }
    if price <= 0 {
        raise ValueError("price must be positive");
    }
    if name in menu {
        raise ValueError(f"{name} is already on the menu");
    }
    dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    return menu.get(name);
}

def dishes_for(station: Station) -> list[str] {
    return sorted([d.name for d in menu.values() if d.station == station]);
}
