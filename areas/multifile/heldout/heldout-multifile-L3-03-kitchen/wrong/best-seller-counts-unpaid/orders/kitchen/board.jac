"""What each kitchen station still has to cook."""

import from core.models { Station, Status }
import core.store as store;

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in store.orders.values() {
        if order.status != Status.OPEN {
            continue;
        }
        for name in order.dishes {
            if store.menu[name].station == station {
                load[name] = load.get(name, 0) + 1;
            }
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    best: Station | None = None;
    best_count = 0;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        count = sum(station_load(station).values());
        if count > best_count {
            best = station;
            best_count = count;
        }
    }
    return best;
}
