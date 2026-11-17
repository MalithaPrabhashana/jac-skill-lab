import from core.models { Station, Status }
import from core.store { reset, menu, orders }
import from menu { add_dish, get_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

test "menu basics" {
    reset();
    seed_menu();
    assert len(menu) == 5;
    burger = get_dish("burger");
    assert burger is not None;
    assert burger.price == 900;
    assert get_dish("missing") is None;
    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert dishes_for(Station.COLD) == ["salad", "soda"];
}

test "add_dish validation" {
    reset();
    had_error: bool = False;
    try {
        add_dish("", 100, Station.GRILL);
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    had_error = False;
    try {
        add_dish("x", 0, Station.GRILL);
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    add_dish("burger", 900, Station.GRILL);
    had_error = False;
    try {
        add_dish("burger", 500, Station.FRY);
    } except ValueError {
        had_error = True;
    }
    assert had_error;
    assert len(menu) == 1;
}

test "order lifecycle" {
    reset();
    seed_menu();
    oid = open_order(5);
    assert order_status(oid) == Status.OPEN;
    add_to_order(oid, "burger");
    add_to_order(oid, "burger");
    assert order_total(oid) == 1800;
    mark_ready(oid);
    assert order_status(oid) == Status.READY;
    total = pay(oid);
    assert total == 1800;
    assert order_status(oid) == Status.PAID;
}

test "order error paths" {
    reset();
    seed_menu();
    had_error: bool = False;
    try {
        open_order(0);
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    had_error = False;
    try {
        add_to_order(999, "burger");
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    oid = open_order(1);
    had_error = False;
    try {
        add_to_order(oid, "nope");
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    had_error = False;
    try {
        mark_ready(oid);
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    add_to_order(oid, "burger");
    mark_ready(oid);
    had_error = False;
    try {
        mark_ready(oid);
    } except ValueError {
        had_error = True;
    }
    assert had_error;

    had_error = False;
    try {
        pay(oid);
        pay(oid);
    } except ValueError {
        had_error = True;
    }
    assert had_error;
}

test "ids restart after reset" {
    reset();
    seed_menu();
    a = open_order(1);
    b = open_order(2);
    assert a == 1;
    assert b == 2;
    reset();
    seed_menu();
    c = open_order(3);
    assert c == 1;
}

test "kitchen board loads and ties" {
    reset();
    seed_menu();
    o1 = open_order(1);
    add_to_order(o1, "burger");
    add_to_order(o1, "fries");
    o2 = open_order(2);
    add_to_order(o2, "fries");
    mark_ready(o2);

    load = station_load(Station.GRILL);
    assert load == {"burger": 1};
    load = station_load(Station.FRY);
    assert load == {"fries": 1};

    assert busiest_station() == Station.GRILL;
}

test "busiest station tie and empty" {
    reset();
    seed_menu();
    assert busiest_station() is None;

    o1 = open_order(1);
    add_to_order(o1, "burger");
    add_to_order(o1, "fries");
    assert busiest_station() == Station.GRILL;
}

test "sales reporting" {
    reset();
    seed_menu();
    o1 = open_order(1);
    add_to_order(o1, "burger");
    add_to_order(o1, "soda");
    mark_ready(o1);
    pay(o1);

    o2 = open_order(1);
    add_to_order(o2, "soda");
    mark_ready(o2);

    assert revenue() == 1200;
    assert best_seller() == "burger";
    assert table_bill(1) == 300;
    assert table_bill(2) == 0;
}

test "best seller tie breaks alphabetically" {
    reset();
    seed_menu();
    o1 = open_order(1);
    add_to_order(o1, "fries");
    add_to_order(o1, "salad");
    mark_ready(o1);
    pay(o1);
    assert best_seller() == "fries";
}

test "best seller none when nothing paid" {
    reset();
    seed_menu();
    assert best_seller() is None;
    assert revenue() == 0;
}
