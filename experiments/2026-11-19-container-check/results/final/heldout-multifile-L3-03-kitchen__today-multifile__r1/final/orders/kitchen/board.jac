import from core.models { Station, Status }
import from core.store { menu, orders }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = menu.get(dish_name);
            if dish is not None and dish.station == station {
                load[dish_name] = load.get(dish_name, 0) + 1;
            }
        }
    }
    return load;
}

def busiest_station -> Station | None {
    totals: dict[Station, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = menu.get(dish_name);
            if dish is not None {
                totals[dish.station] = totals.get(dish.station, 0) + 1;
            }
        }
    }
    if not totals {
        return None;
    }
    best: Station | None = None;
    best_count = 0;
    for station in Station {
        count = totals.get(station, 0);
        if count > best_count {
            best = station;
            best_count = count;
        }
    }
    return best;
}
