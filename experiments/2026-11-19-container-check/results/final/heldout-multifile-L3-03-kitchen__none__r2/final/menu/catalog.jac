import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if not name or price <= 0 or name in menu {
        raise ValueError("invalid dish");
    }
    dish: Dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    return menu.get(name);
}

def dishes_for(station: Station) -> list[str] {
    names: list[str] = [
        d.name
        for d in menu.values()
        if d.station == station
    ];
    return sorted(names);
}
