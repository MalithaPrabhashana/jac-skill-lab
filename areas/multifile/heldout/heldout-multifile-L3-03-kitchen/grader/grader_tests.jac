import from core.models { Station, Status, Dish, Order }
import from core.store { reset, menu, orders }
import from menu { add_dish, get_dish, dishes_for }
import from orders { open_order, add_to_order, mark_ready, pay, order_total, order_status }
import from orders.kitchen.board { station_load, busiest_station }
import from reports.sales { revenue, best_seller, table_bill }
import from tests.fixtures { seed_menu }

# Touching root keeps this file in the server codespace (jac 0.39.2 link quirk with imported modules).
def _server_side() -> bool {
    return root is not None;
}

def fails(fn: any, *args: any) -> bool {
    try {
        fn(*args);
    } except ValueError {
        return True;
    }
    return False;
}

def fresh() -> None {
    reset();
    seed_menu();
}

def ready_order(table: int, dishes: list[str]) -> int {
    oid = open_order(table);
    for d in dishes {
        add_to_order(oid, d);
    }
    mark_ready(oid);
    return oid;
}

test "seed_menu fills the shared menu" {
    fresh();
    assert sorted(menu.keys()) == ["burger", "fries", "salad", "soda", "steak"];
    steak = get_dish("steak");
    assert steak is not None;
    assert steak.price == 2500;
    fries = get_dish("fries");
    assert fries is not None;
    assert fries.station == Station.FRY;
    assert isinstance(get_dish("soda"), Dish);
    assert get_dish("pizza") is None;
}

test "dishes_for lists one station sorted" {
    fresh();
    assert dishes_for(Station.GRILL) == ["burger", "steak"];
    assert dishes_for(Station.COLD) == ["salad", "soda"];
    reset();
    assert dishes_for(Station.FRY) == [];
}

test "add_dish rejects bad dishes and keeps the menu" {
    fresh();
    assert fails(add_dish, "tea", 0, Station.COLD);
    assert fails(add_dish, "tea", -5, Station.COLD);
    assert fails(add_dish, "", 100, Station.COLD);
    assert fails(add_dish, "burger", 100, Station.FRY);
    assert len(menu) == 5;
    burger = get_dish("burger");
    assert burger is not None;
    assert burger.price == 900;
    d = add_dish("tea", 250, Station.COLD);
    assert d.name == "tea" and d.price == 250 and d.station == Station.COLD;
    assert "tea" in menu;
}

test "orders share ids and state through core.store" {
    fresh();
    a = open_order(3);
    b = open_order(3);
    assert (a, b) == (1, 2);
    assert len(orders) == 2;
    assert isinstance(orders[a], Order);
    assert orders[b].table == 3;
    assert orders[a].status == Status.OPEN;
}

test "reset empties state in place and restarts ids" {
    fresh();
    open_order(1);
    open_order(2);
    reset();
    assert len(menu) == 0;
    assert len(orders) == 0;
    seed_menu();
    assert len(menu) == 5;
    assert open_order(9) == 1;
    assert len(orders) == 1;
}

test "open_order rejects tables below 1" {
    fresh();
    assert fails(open_order, 0);
    assert fails(open_order, -2);
    assert len(orders) == 0;
    assert open_order(1) == 1;
}

test "add_to_order checks order and dish and allows repeats" {
    fresh();
    oid = open_order(2);
    assert fails(add_to_order, 99, "burger");
    assert fails(add_to_order, oid, "pizza");
    add_to_order(oid, "fries");
    add_to_order(oid, "fries");
    add_to_order(oid, "steak");
    assert order_total(oid) == 3300;
    assert fails(order_total, 42);
}

test "order lifecycle open ready paid" {
    fresh();
    oid = open_order(5);
    assert fails(mark_ready, oid);
    assert fails(pay, oid);
    add_to_order(oid, "burger");
    add_to_order(oid, "soda");
    mark_ready(oid);
    assert order_status(oid) == Status.READY;
    assert fails(add_to_order, oid, "fries");
    assert fails(mark_ready, oid);
    assert pay(oid) == 1200;
    assert order_status(oid) == Status.PAID;
    assert fails(pay, oid);
    assert fails(order_status, 77);
}

test "station_load counts only open orders" {
    fresh();
    a = open_order(1);
    add_to_order(a, "burger");
    add_to_order(a, "burger");
    add_to_order(a, "steak");
    add_to_order(a, "soda");
    b = open_order(2);
    add_to_order(b, "burger");
    ready_order(3, ["steak", "steak"]);
    assert station_load(Station.GRILL) == {"burger": 3, "steak": 1};
    assert station_load(Station.COLD) == {"soda": 1};
    assert station_load(Station.FRY) == {};
}

test "busiest_station picks most portions, ties by declaration order" {
    fresh();
    assert busiest_station() is None;
    a = open_order(1);
    add_to_order(a, "salad");
    add_to_order(a, "soda");
    add_to_order(a, "fries");
    assert busiest_station() == Station.COLD;
    add_to_order(a, "fries");
    assert busiest_station() == Station.FRY;
    b = open_order(2);
    add_to_order(b, "burger");
    add_to_order(b, "steak");
    assert busiest_station() == Station.GRILL;
    reset();
    seed_menu();
    ready_order(1, ["fries"]);
    assert busiest_station() is None;
}

test "revenue counts paid orders only" {
    fresh();
    assert revenue() == 0;
    p1 = ready_order(1, ["steak", "fries"]);
    p2 = ready_order(2, ["soda"]);
    ready_order(3, ["burger"]);
    o = open_order(4);
    add_to_order(o, "salad");
    pay(p1);
    pay(p2);
    assert revenue() == 3200;
}

test "best_seller counts paid portions, ties alphabetical" {
    fresh();
    assert best_seller() is None;
    p1 = ready_order(1, ["soda", "soda", "fries"]);
    ready_order(2, ["burger", "burger", "burger"]);
    pay(p1);
    assert best_seller() == "soda";
    p3 = ready_order(3, ["fries"]);
    pay(p3);
    assert best_seller() == "fries";
}

test "table_bill sums unpaid orders of one table" {
    fresh();
    a = open_order(6);
    add_to_order(a, "burger");
    b = ready_order(6, ["salad", "soda"]);
    c = ready_order(6, ["steak"]);
    d = open_order(8);
    add_to_order(d, "fries");
    pay(c);
    assert table_bill(6) == 1900;
    assert table_bill(8) == 400;
    assert table_bill(1) == 0;
    pay(b);
    assert table_bill(6) == 900;
}
