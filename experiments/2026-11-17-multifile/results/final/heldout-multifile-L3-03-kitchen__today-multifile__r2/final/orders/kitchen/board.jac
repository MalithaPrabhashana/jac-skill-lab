import from core.models { Station, Status }
import from core.store { orders, menu }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            if menu[name].station == station {
                load[name] = load.get(name, 0) + 1;
            }
        }
    }
    return load;
}

def busiest_station -> Station | None {
    counts: dict[Station, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            station = menu[name].station;
            counts[station] = counts.get(station, 0) + 1;
        }
    }
    if len(counts) == 0 {
        return None;
    }
    best: Station | None = None;
    best_count = 0;
    for station in Station {
        count = counts.get(station, 0);
        if count > best_count {
            best = station;
            best_count = count;
        }
    }
    return best;
}
