import from core.models { Dish, Station }
import from core.store { menu }

def add_dish(name: str, price: int, station: Station) -> Dish {
    if name == "" or price <= 0 or name in menu {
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
    names = [n for n in menu.keys() if menu[n].station == station];
    names.sort();
    return names;
}
