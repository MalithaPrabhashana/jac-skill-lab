import from core.store { reset, menu, orders }
import from core.models { Station, Status }
import from menu { add_dish, get_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

test "basic flow" {
    reset();
    seed_menu();

    assert len(menu) == 5;
    burger = get_dish("burger");
    assert burger != None and burger.price == 900;
    assert get_dish("missing") == None;
    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert dishes_for(Station.COLD) == ["salad", "soda"];

    oid = open_order(5);
    assert oid == 1;
    add_to_order(oid, "burger");
    add_to_order(oid, "soda");
    assert order_total(oid) == 1200;
    assert order_status(oid) == Status.OPEN;

    load = station_load(Station.GRILL);
    assert load == {"burger": 1};
    assert busiest_station() == Station.GRILL;

    mark_ready(oid);
    assert order_status(oid) == Status.READY;
    assert table_bill(5) == 1200;

    total = pay(oid);
    assert total == 1200;
    assert order_status(oid) == Status.PAID;
    assert revenue() == 1200;
    assert best_seller() == "burger";
    assert table_bill(5) == 0;
    assert busiest_station() == None;
    assert station_load(Station.GRILL) == {};
}

test "errors" {
    reset();
    seed_menu();

    err1 = False;
    try {
        add_dish("", 100, Station.GRILL);
    } except ValueError {
        err1 = True;
    }
    assert err1;

    err2 = False;
    try {
        add_dish("burger", 500, Station.GRILL);
    } except ValueError {
        err2 = True;
    }
    assert err2;

    err3 = False;
    try {
        open_order(0);
    } except ValueError {
        err3 = True;
    }
    assert err3;

    oid = open_order(2);
    err4 = False;
    try {
        mark_ready(oid);
    } except ValueError {
        err4 = True;
    }
    assert err4;

    add_to_order(oid, "fries");
    mark_ready(oid);
    err5 = False;
    try {
        add_to_order(oid, "fries");
    } except ValueError {
        err5 = True;
    }
    assert err5;

    err6 = False;
    try {
        pay(oid);
        pay(oid);
    } except ValueError {
        err6 = True;
    }
    assert err6;
}
