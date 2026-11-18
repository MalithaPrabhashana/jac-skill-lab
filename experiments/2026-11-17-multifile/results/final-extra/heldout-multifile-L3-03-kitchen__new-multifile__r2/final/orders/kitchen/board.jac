import from core.models { Station, Status, Order }
import from core.store { menu, orders }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = menu[dish_name];
            if dish.station == station {
                if dish_name in load {
                    load[dish_name] = load[dish_name] + 1;
                } else {
                    load[dish_name] = 1;
                }
            }
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    counts: dict[Station, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for dish_name in order.dishes {
            dish = menu[dish_name];
            if dish.station in counts {
                counts[dish.station] = counts[dish.station] + 1;
            } else {
                counts[dish.station] = 1;
            }
        }
    }
    if len(counts) == 0 {
        return None;
    }
    best: Station | None = None;
    best_count: int = -1;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        if station in counts and counts[station] > best_count {
            best_count = counts[station];
            best = station;
        }
    }
    return best;
}
