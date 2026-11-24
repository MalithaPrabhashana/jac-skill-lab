import from core.models { Station, Status }
import from core.store { orders, menu }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.OPEN {
            for name in order.dishes {
                dish = menu[name];
                if dish.station == station {
                    if name in load {
                        load[name] = load[name] + 1;
                    } else {
                        load[name] = 1;
                    }
                }
            }
        }
    }
    return load;
}

def busiest_station() -> Station | None {
    totals: dict[Station, int] = {};
    for order in orders.values() {
        if order.status == Status.OPEN {
            for name in order.dishes {
                dish = menu[name];
                if dish.station in totals {
                    totals[dish.station] = totals[dish.station] + 1;
                } else {
                    totals[dish.station] = 1;
                }
            }
        }
    }
    if len(totals) == 0 {
        return None;
    }
    best: Station | None = None;
    best_count = -1;
    for station in [Station.GRILL, Station.FRY, Station.COLD] {
        count = totals.get(station, 0);
        if count > best_count {
            best_count = count;
            best = station;
        }
    }
    return best;
}
