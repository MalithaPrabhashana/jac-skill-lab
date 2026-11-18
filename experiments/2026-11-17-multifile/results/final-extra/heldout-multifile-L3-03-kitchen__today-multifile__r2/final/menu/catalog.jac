import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if name == "" {
        raise ValueError("dish name must not be empty");
    }
    if price <= 0 {
        raise ValueError("dish price must be positive");
    }
    if name in menu {
        raise ValueError(f"dish already on the menu: {name}");
    }
    dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    return menu.get(name);
}

def dishes_for(station: Station) -> list[str] {
    names: list[str] = [
        dish.name for dish in menu.values() if dish.station == station
    ];
    names.sort();
    return names;
}
