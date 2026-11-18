"""Kitchen board: what is still to cook, by station."""

import from core.models { Station, Status }
import from core.store { orders }
import from menu { get_dish }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = get_dish(dish_name);
            if dish is None or dish.station != station {
                continue;
            }
            load[dish_name] = load.get(dish_name, 0) + 1;
        }
    }
    return load;
}

def busiest_station -> Station | None {
    best: Station | None = None;
    best_count = 0;
    for station in Station {
        count = 0;
        for portions in station_load(station).values() {
            count += portions;
        }
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
