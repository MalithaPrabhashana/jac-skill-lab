import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if not name or price <= 0 or name in menu {
        raise ValueError("invalid dish");
    }
    dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    return menu.get(name);
}

def dishes_for(station: Station) -> list[str] {
    names = [];
    for (n, d) in menu.items() {
        if d.station == station {
            names.append(n);
        }
    }
    names.sort();
    return names;
}
