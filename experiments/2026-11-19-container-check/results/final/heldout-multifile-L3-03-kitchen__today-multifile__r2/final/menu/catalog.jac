import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if not name {
        raise ValueError("dish name must not be empty");
    }
    if price <= 0 {
        raise ValueError("dish price must be positive");
    }
    if name in menu {
        raise ValueError(f"dish '{name}' is already on the menu");
    }
    dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    return menu.get(name);
}

def dishes_for(station: Station) -> list[str] {
    names: list[str] = [d.name for d in menu.values() if d.station == station];
    return sorted(names);
}
