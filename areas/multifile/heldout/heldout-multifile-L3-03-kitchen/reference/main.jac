"""Kitchen demo."""

import from core.store { reset }
import from orders { open_order, add_to_order, mark_ready, pay }
import from orders.kitchen.board { busiest_station }
import from reports.sales { revenue, best_seller }
import from tests.fixtures { seed_menu }

with entry:__main__ {
    reset();
    seed_menu();
    first = open_order(4);
    add_to_order(first, "burger");
    add_to_order(first, "fries");
    second = open_order(7);
    add_to_order(second, "steak");
    print(busiest_station());
    mark_ready(first);
    print(pay(first));
    print(revenue(), best_seller());
}
