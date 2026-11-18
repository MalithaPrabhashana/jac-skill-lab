import from core.models { Station, Status, Dish, Order }
import from core.store { reset, menu, orders }
import from menu { add_dish, get_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

test "reset clears state and ids restart" {
    reset();
    seed_menu();
    o1 = open_order(1);
    reset();
    assert len(menu) == 0;
    assert len(orders) == 0;
    seed_menu();
    o2 = open_order(2);
    assert o2 == 1;
}

test "add_dish validation" {
    reset();
    add_dish("burger", 900, Station.GRILL);
    found = get_dish("burger");
    assert found is not None;
    assert found.price == 900;
    err = False;
    try {
        add_dish("burger", 500, Station.FRY);
    } except ValueError as e {
        err = True;
    }
    assert err;
    err = False;
    try {
        add_dish("", 500, Station.FRY);
    } except ValueError as e {
        err = True;
    }
    assert err;
    err = False;
    try {
        add_dish("nope", 0, Station.FRY);
    } except ValueError as e {
        err = True;
    }
    assert err;
    assert get_dish("missing") is None;
}

test "dishes_for sorted" {
    reset();
    add_dish("steak", 2500, Station.GRILL);
    add_dish("burger", 900, Station.GRILL);
    add_dish("fries", 400, Station.FRY);
    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert dishes_for(Station.COLD) == [];
}

test "orders do not share dish lists" {
    reset();
    seed_menu();
    a = open_order(1);
    b = open_order(2);
    add_to_order(a, "burger");
    assert orders[b].dishes == [];
    assert orders[a].dishes == ["burger"];
}

test "order lifecycle" {
    reset();
    seed_menu();
    oid = open_order(3);
    assert order_status(oid) == Status.OPEN;
    err = False;
    try {
        mark_ready(oid);
    } except ValueError as e {
        err = True;
    }
    assert err;
    add_to_order(oid, "burger");
    add_to_order(oid, "soda");
    assert order_total(oid) == 1200;
    mark_ready(oid);
    assert order_status(oid) == Status.READY;
    err = False;
    try {
        add_to_order(oid, "soda");
    } except ValueError as e {
        err = True;
    }
    assert err;
    total = pay(oid);
    assert total == 1200;
    assert order_status(oid) == Status.PAID;
    err = False;
    try {
        pay(oid);
    } except ValueError as e {
        err = True;
    }
    assert err;
}

test "unknown order id raises" {
    reset();
    seed_menu();
    err = False;
    try {
        add_to_order(999, "burger");
    } except ValueError as e {
        err = True;
    }
    assert err;
    err = False;
    try {
        order_status(999);
    } except ValueError as e {
        err = True;
    }
    assert err;
}

test "open_order rejects bad table" {
    reset();
    err = False;
    try {
        open_order(0);
    } except ValueError as e {
        err = True;
    }
    assert err;
}

test "add_to_order rejects unknown dish" {
    reset();
    seed_menu();
    oid = open_order(1);
    err = False;
    try {
        add_to_order(oid, "pizza");
    } except ValueError as e {
        err = True;
    }
    assert err;
}

test "station_load and busiest_station" {
    reset();
    seed_menu();
    a = open_order(1);
    add_to_order(a, "burger");
    add_to_order(a, "burger");
    add_to_order(a, "fries");
    b = open_order(2);
    add_to_order(b, "steak");
    mark_ready(b);
    assert station_load(Station.GRILL) == {"burger": 2};
    assert station_load(Station.FRY) == {"fries": 1};
    assert station_load(Station.COLD) == {};
    assert busiest_station() == Station.GRILL;
}

test "busiest_station tie goes to first declared" {
    reset();
    seed_menu();
    a = open_order(1);
    add_to_order(a, "burger");
    add_to_order(a, "fries");
    assert busiest_station() == Station.GRILL;
}

test "busiest_station none when no open orders" {
    reset();
    seed_menu();
    a = open_order(1);
    add_to_order(a, "burger");
    mark_ready(a);
    pay(a);
    assert busiest_station() is None;
}

test "reports revenue and best seller and table bill" {
    reset();
    seed_menu();
    a = open_order(1);
    add_to_order(a, "burger");
    add_to_order(a, "soda");
    mark_ready(a);
    pay(a);

    b = open_order(1);
    add_to_order(b, "soda");
    mark_ready(b);
    pay(b);

    c = open_order(2);
    add_to_order(c, "fries");

    assert revenue() == 900 + 300 + 300;
    assert best_seller() == "soda";
    assert table_bill(1) == 0;
    assert table_bill(2) == 400;
    assert table_bill(3) == 0;
}

test "best_seller tie breaks alphabetically" {
    reset();
    seed_menu();
    a = open_order(1);
    add_to_order(a, "soda");
    add_to_order(a, "fries");
    mark_ready(a);
    pay(a);
    assert best_seller() == "fries";
}

test "best_seller none when nothing paid" {
    reset();
    seed_menu();
    assert best_seller() is None;
    assert revenue() == 0;
}
