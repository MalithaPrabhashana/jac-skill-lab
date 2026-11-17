import from core.models { Station, Status }
import from core.store { menu, orders }
import from menu { dishes_for }

def station_load(station: Station) -> dict[str, int] {
    counts: dict[str, int] = {};
    for name in dishes_for(station) {
        counts[name] = 0;
    }
    for order in orders.values() {
        if order.status == Status.OPEN {
            for name in order.dishes {
                if name in counts {
                    counts[name] += 1;
                }
            }
        }
    }
    for name in list(counts.keys()) {
        if counts[name] == 0 {
            counts.pop(name);
        }
    }
    return counts;
}

def busiest_station() -> Station | None {
    best: Station | None = None;
    best_count = 0;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        count = 0;
        for amount in station_load(station).values() {
            count += amount;
        }
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
