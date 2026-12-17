test "the creator of a trip is its first member, and nobody else is" {
    id = make_trip("ana", "Lisbon", "eur");
    assert members_of(trip_named(id)) == ["ana"];
    assert trip_named(id).currency == "EUR";
}

test "someone who has not joined a trip cannot see it" {
    id = make_trip("ana", "Lisbon", "EUR");
    refused = False;
    try {
        view_for(id, "ben");
    } except PermissionError {
        refused = True;
    }
    assert refused, "a stranger could see the trip";
}

test "an invite code, in any case, makes the person a member who can see the trip" {
    id = make_trip("ana", "Lisbon", "EUR");
    code = trip_named(id).code;
    join_by_code("ben", code.lower());
    assert members_of(trip_named(id)) == ["ana", "ben"];
    assert view_for(id, "ben").name == "Lisbon";
}

test "joining twice, or with a wrong code, is refused" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    try {
        join_by_code("ben", trip_named(id).code);
        assert False, "joined twice";
    } except ValueError {}
    try {
        join_by_code("cy", "NOTACODE");
        assert False, "joined with a wrong code";
    } except ValueError {}
}

test "a stranger cannot add, change or delete an expense of a trip" {
    id = make_trip("ana", "Lisbon", "EUR");
    eid = make_expense("ana", id, "Dinner", "30.00", "ana", "equal", ["ana"], {});
    refused = 0;
    try {
        make_expense("ben", id, "Taxi", "5.00", "ben", "equal", ["ben"], {});
    } except PermissionError {
        refused += 1;
    }
    try {
        change_expense("ben", eid, "Dinner", "1.00", "ben", "equal", ["ben"], {});
    } except PermissionError {
        refused += 1;
    }
    try {
        drop_expense("ben", eid);
    } except PermissionError {
        refused += 1;
    }
    assert refused == 3;
    assert view_for(id, "ana").expenses[0].amount == "30.00";
}

test "a member can change and delete any expense of the trip" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    eid = make_expense("ana", id, "Dinner", "30.00", "ana", "equal", ["ana", "ben"], {});
    change_expense("ben", eid, "Dinner out", "31.00", "ana", "equal", ["ana", "ben"], {});
    row = view_for(id, "ben").expenses[0];
    assert row.what == "Dinner out" and row.amount == "31.00";
    drop_expense("ben", eid);
    assert len(view_for(id, "ana").expenses) == 0;
}

test "an equal split of 10.00 among three is 3.34, 3.33 and 3.33, in name order" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    join_by_code("cy", trip_named(id).code);
    make_expense("cy", id, "Tolls", "10.00", "cy", "equal", ["cy", "ben", "ana"], {});
    row = view_for(id, "ana").expenses[0];
    assert row.shares == "ana 3.34, ben 3.33, cy 3.33";
}

test "a leaving member must have a zero balance" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    eid = make_expense("ana", id, "Dinner", "10.00", "ana", "equal", ["ana", "ben"], {});
    try {
        leave_trip_for("ben", id);
        assert False, "a member with a balance left";
    } except ValueError {}
    drop_expense("ana", eid);
    leave_trip_for("ben", id);
    assert members_of(trip_named(id)) == ["ana"];
}

test "expenses are listed newest first" {
    id = make_trip("ana", "Lisbon", "EUR");
    make_expense("ana", id, "First", "1.00", "ana", "equal", ["ana"], {});
    make_expense("ana", id, "Second", "2.00", "ana", "equal", ["ana"], {});
    assert [e.what for e in view_for(id, "ana").expenses] == ["Second", "First"];
}

test "a payment changes the balances the way an expense does" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    make_expense("ana", id, "Dinner", "10.00", "ana", "equal", ["ana", "ben"], {});
    make_payment("ben", id, "ben", "ana", "5.00");
    rows = {r.user: r.cents for r in view_for(id, "ana").rows};
    assert rows == {"ana": 0, "ben": 0};
}

test "the settle-up plan clears every balance in the fewest payments" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    join_by_code("cy", trip_named(id).code);
    make_expense("ana", id, "Hotel", "30.00", "ana", "equal", ["ana", "ben", "cy"], {});
    view = view_for(id, "ben");
    assert [r.cents for r in view.rows] == [2000, -1000, -1000];
    assert len(view.settle) == 2;
    for t in view.settle {
        make_payment("ben", id, t.payer, t.payee, t.amount);
    }
    assert [r.cents for r in view_for(id, "ana").rows] == [0, 0, 0];
    assert len(view_for(id, "ana").settle) == 0;
}

test "a payment needs two different members of the trip" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    refused = 0;
    try {
        make_payment("ben", id, "ben", "ben", "5.00");
    } except ValueError {
        refused += 1;
    }
    try {
        make_payment("ben", id, "ben", "dan", "5.00");
    } except ValueError {
        refused += 1;
    }
    try {
        make_payment("ben", id, "ben", "ana", "0");
    } except ValueError {
        refused += 1;
    }
    assert refused == 3;
    assert len(view_for(id, "ana").payments) == 0;
}

test "a stranger cannot record a payment in a trip" {
    id = make_trip("ana", "Lisbon", "EUR");
    refused = False;
    try {
        make_payment("eve", id, "ana", "eve", "5.00");
    } except PermissionError {
        refused = True;
    }
    assert refused;
}

test "someone who left at a zero balance keeps the books of those who stay right" {
    id = make_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", trip_named(id).code);
    join_by_code("cy", trip_named(id).code);
    make_expense("ben", id, "Taxi", "9.00", "ben", "equal", ["ben", "cy"], {});
    make_payment("cy", id, "cy", "ben", "4.50");
    leave_trip_for("ben", id);
    assert members_of(trip_named(id)) == ["ana", "cy"];
    rows = books_of(trip_named(id));
    assert sum([r.balance for r in rows]) == 0;
    view = view_for(id, "cy");
    assert [r.user for r in view.rows] == ["ana", "ben (left)", "cy"];
    assert [r.cents for r in view.rows] == [0, 0, 0];
    assert len(view.settle) == 0;
}

test "a trip holds at most twelve people, counting those who have left" {
    id = make_trip("ana", "Lisbon", "EUR");
    code = trip_named(id).code;
    for n in range(11) {
        join_by_code(f"guest{n}", code);
    }
    assert len(members_of(trip_named(id))) == 12;
    try {
        join_by_code("late", code);
        assert False, "a thirteenth person joined";
    } except ValueError {}
}
