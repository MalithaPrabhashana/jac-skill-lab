import from core.models { Station, Status }
import from core.store { reset, menu, orders }
import from menu { add_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

test "full flow" {
    reset();
    seed_menu();

    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert dishes_for(Station.COLD) == ["salad", "soda"];

    o1: int = open_order(5);
    add_to_order(o1, "burger");
    add_to_order(o1, "burger");
    add_to_order(o1, "fries");

    o2: int = open_order(3);
    add_to_order(o2, "steak");

    assert order_total(o1) == 900 * 2 + 400;
    assert station_load(Station.GRILL) == {"burger": 2, "steak": 1};
    assert busiest_station() == Station.GRILL;
    assert table_bill(5) == 900 * 2 + 400;

    mark_ready(o1);
    assert order_status(o1) == Status.READY;
    paid_total: int = pay(o1);
    assert paid_total == 900 * 2 + 400;
    assert order_status(o1) == Status.PAID;

    assert revenue() == 900 * 2 + 400;
    assert best_seller() == "burger";
    assert table_bill(5) == 0;

    mark_ready(o2);
    pay(o2);
    assert best_seller() == "burger";
}

test "errors" {
    reset();
    seed_menu();

    err: bool = False;
    try {
        open_order(0);
    } except ValueError {
        err = True;
    }
    assert err;

    o: int = open_order(1);
    err = False;
    try {
        add_to_order(o, "nope");
    } except ValueError {
        err = True;
    }
    assert err;

    err = False;
    try {
        mark_ready(o);
    } except ValueError {
        err = True;
    }
    assert err;

    err = False;
    try {
        add_dish("", 100, Station.GRILL);
    } except ValueError {
        err = True;
    }
    assert err;
}
