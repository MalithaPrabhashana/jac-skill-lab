import from core.models { Station, Dish }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if (name == "") or (price <= 0) or (name in menu) {
        raise ValueError("invalid dish");
    }
    dish: Dish = Dish(name=name, price=price, station=station);
    menu[name] = dish;
    return dish;
}

def get_dish(name: str) -> Dish | None {
    if name in menu {
        return menu[name];
    }
    return None;
}

def dishes_for(station: Station) -> list[str] {
    names: list[str] = [];
    for name in menu.keys() {
        if menu[name].station == station {
            names.append(name);
        }
    }
    return sorted(names);
}
