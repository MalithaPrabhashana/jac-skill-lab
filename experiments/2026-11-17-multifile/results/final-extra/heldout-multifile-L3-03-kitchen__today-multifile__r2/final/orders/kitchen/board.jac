import from core.models { Station, Status }
import from core.store { orders }
import from menu.catalog { get_dish }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = get_dish(dish_name);
            if dish is not None and dish.station == station {
                load[dish_name] = load.get(dish_name, 0) + 1;
            }
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    best: Station | None = None;
    best_count: int = 0;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        count: int = sum(station_load(station).values());
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
