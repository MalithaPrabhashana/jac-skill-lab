import from core.models { Status, Station }
import from core.store { orders }
import from menu { get_dish }

def station_load(station: Station) -> dict[str, int] {
    result: dict[str, int] = {};
    for order in orders.values() {
        if (order.status == Status.OPEN) {
            for name in order.dishes {
                dish = get_dish(name);
                if (dish is None) {
                    continue;
                }
                if (dish.station == station) {
                    if (name in result) {
                        result[name] = result[name] + 1;
                    } else {
                        result[name] = 1;
                    }
                }
            }
        }
    }
    return result;
}

def busiest_station() -> Station | None {
    loads: dict[Station, int] = {};
    for order in orders.values() {
        if (order.status == Status.OPEN) {
            for name in order.dishes {
                dish = get_dish(name);
                if (dish is None) {
                    continue;
                }
                st = dish.station;
                if (st in loads) {
                    loads[st] = loads[st] + 1;
                } else {
                    loads[st] = 1;
                }
            }
        }
    }
    if (len(loads) == 0) {
        return None;
    }
    best: Station | None = None;
    best_count = -1;
    for st in [Station.GRILL, Station.FRY, Station.COLD] {
        count = loads.get(st, 0);
        if (count > best_count) {
            best_count = count;
            best = st;
        }
    }
    return best;
}
