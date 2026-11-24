import from core.models { Station, Status }
import from core.store { orders, menu }

def station_load(station: Station) -> dict[str, int] {
    counts: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            if menu[name].station == station {
                counts[name] = counts.get(name, 0) + 1;
            }
        }
    }
    return counts;
}

def busiest_station() -> Station | None {
    best: Station | None = None;
    best_count = 0;
    for station in Station {
        count = sum(station_load(station).values());
        if best is None or count > best_count {
            best = station;
            best_count = count;
        }
    }
    if best_count == 0 {
        return None;
    }
    return best;
}
