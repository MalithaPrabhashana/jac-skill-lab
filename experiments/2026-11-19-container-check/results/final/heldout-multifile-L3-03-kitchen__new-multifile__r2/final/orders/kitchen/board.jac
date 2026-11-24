import from core.models { Station, Status }
import from core.store { menu, orders }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            if menu[name].station == station {
                if name in load {
                    load[name] = load[name] + 1;
                } else {
                    load[name] = 1;
                }
            }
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
        for name in order.dishes {
            station: Station = menu[name].station;
            if station in totals {
                totals[station] = totals[station] + 1;
            } else {
                totals[station] = 1;
            }
        }
    }
    best: Station | None = None;
    best_count: int = 0;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        count: int = totals[station] if station in totals else 0;
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
