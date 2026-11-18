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
            if dish is None or dish.station != station {
                continue;
            }
            load[dish_name] = load.get(dish_name, 0) + 1;
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    totals: dict[Station, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = menu.get(dish_name);
            if dish is None {
                continue;
            }
            totals[dish.station] = totals.get(dish.station, 0) + 1;
        }
    }
    if len(totals) == 0 {
        return None;
    }
    best: Station | None = None;
    best_count: int = -1;
    for station in Station {
        count = totals.get(station, 0);
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
