import from core.models { Station, Status }
import from core.store { orders }
import from menu.catalog { get_dish }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            dish = get_dish(name);
            if dish is None or dish.station != station {
                continue;
            }
            load[name] = load.get(name, 0) + 1;
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    stations = [Station.GRILL, Station.FRY, Station.COLD];
    best: Station | None = None;
    best_count = 0;
    for station in stations {
        count = sum(station_load(station).values());
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
