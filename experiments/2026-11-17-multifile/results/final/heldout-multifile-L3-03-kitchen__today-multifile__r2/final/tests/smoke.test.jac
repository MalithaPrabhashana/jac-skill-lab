import from core.store { reset, menu, orders }
import from core.models { Station, Status }
import from menu { add_dish, get_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

test "menu_basics" {
    reset();
    seed_menu();
    assert len(menu) == 5;
    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert get_dish("nope") is None;
    try {
        add_dish("burger", 100, Station.GRILL);
        assert False;
    } except ValueError {}
    try {
        add_dish("x", 0, Station.GRILL);
        assert False;
    } except ValueError {}
}

test "order_flow" {
    reset();
    seed_menu();
    oid = open_order(5);
    assert oid == 1;
    add_to_order(oid, "burger");
    add_to_order(oid, "fries");
    add_to_order(oid, "burger");
    assert order_total(oid) == 900 + 400 + 900;
    assert order_status(oid) == Status.OPEN;
    mark_ready(oid);
    assert order_status(oid) == Status.READY;
    total = pay(oid);
    assert total == 900 + 400 + 900;
    assert order_status(oid) == Status.PAID;

    try {
        add_to_order(oid, "burger");
        assert False;
    } except ValueError {}
    try {
        pay(oid);
        assert False;
    } except ValueError {}
    try {
        order_status(999);
        assert False;
    } except ValueError {}
}

test "open_order_validation" {
    reset();
    seed_menu();
    try {
        open_order(0);
        assert False;
    } except ValueError {}

    oid = open_order(3);
    try {
        mark_ready(oid);
        assert False;
    } except ValueError {}
}

test "board_and_reports" {
    reset();
    seed_menu();
    o1 = open_order(1);
    add_to_order(o1, "burger");
    add_to_order(o1, "burger");
    add_to_order(o1, "fries");

    o2 = open_order(2);
    add_to_order(o2, "salad");

    assert station_load(Station.GRILL) == {"burger": 2};
    assert station_load(Station.FRY) == {"fries": 1};
    assert station_load(Station.COLD) == {"salad": 1};
    assert busiest_station() == Station.GRILL;

    assert table_bill(1) == 900 + 900 + 400;
    assert table_bill(2) == 700;
    assert table_bill(9) == 0;

    mark_ready(o1);
    pay(o1);
    mark_ready(o2);
    pay(o2);

    assert revenue() == 900 + 900 + 400 + 700;
    assert best_seller() == "burger";
    assert table_bill(1) == 0;

    reset();
    seed_menu();
    assert busiest_station() is None;
    assert best_seller() is None;
}
