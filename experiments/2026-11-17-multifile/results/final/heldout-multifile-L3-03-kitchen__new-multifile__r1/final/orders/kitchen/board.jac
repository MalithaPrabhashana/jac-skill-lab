import from core.models { Station, Status, Order }
import from core.store { menu, orders }

def station_load(station: Station) -> dict[str, int] {
    load: dict[str, int] = {};
    for order in orders.values() {
        if order.status == Status.OPEN {
            for dish_name in order.dishes {
                if menu[dish_name].station == station {
                    if dish_name in load {
                        load[dish_name] = load[dish_name] + 1;
                    } else {
                        load[dish_name] = 1;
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
            for dish_name in order.dishes {
                station: Station = menu[dish_name].station;
                if station in totals {
                    totals[station] = totals[station] + 1;
                } else {
                    totals[station] = 1;
                }
            }
        }
    }
    if len(totals) == 0 {
        return None;
    }
    best: Station | None = None;
    best_count: int = -1;
    for station in Station {
        if station in totals {
            if totals[station] > best_count {
                best_count = totals[station];
                best = station;
            }
        }
    }
    return best;
}
