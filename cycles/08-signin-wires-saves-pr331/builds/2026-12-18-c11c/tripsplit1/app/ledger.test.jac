test "the creator of a trip is its first member, and it has an invite code" {
    ana = person_for("ana at t1.example");
    t = new_trip(ana, "  Lisbon   2027 ", "eur");
    assert t.name == "Lisbon 2027";
    assert t.currency == "EUR";
    assert len(t.code) == 6;
    assert [p.user for p in members_of(t)] == ["ana at t1.example"];
    assert trips_of(ana) == [t];
}

test "a person is made once, with the email their account name holds" {
    a = person_for("bo at t2.example");
    b = person_for("bo at t2.example");
    assert a is b;
    assert a.email == "bo@t2.example";
    assert a.name == "bo";
}

test "someone who is not a member can neither see nor find a trip" {
    ana = person_for("ana at t3.example");
    eve = person_for("eve at t3.example");
    t = new_trip(ana, "Porto", "EUR");
    refused = False;
    try {
        trip_for(eve, jid(t));
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
    assert trips_of(eve) == [];
}

test "a made-up or wrong id is refused like a stranger's trip" {
    ana = person_for("ana at t4.example");
    refused = 0;
    for id in ["nonsense", "0" * 32, jid(ana)] {
        try {
            trip_for(ana, id);
        } except RemoteRejected {
            refused += 1;
        }
    }
    assert refused == 3;
}

test "the invite code lets anyone join, in any case and spacing, once" {
    ana = person_for("ana at t5.example");
    ben = person_for("ben at t5.example");
    t = new_trip(ana, "Rome", "EUR");
    code = t.code[:3].lower() + " " + t.code[3:];
    assert join_by_code(ben, code) is t;
    assert join_by_code(ben, t.code) is t;
    assert [p.user for p in members_of(t)] == ["ana at t5.example", "ben at t5.example"];
    assert trip_for(ben, jid(t)) is t;
}

test "an unknown invite code is refused" {
    ben = person_for("ben at t6.example");
    refused = False;
    try {
        join_by_code(ben, "ZZZZZZZZ");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a member who leaves loses the trip, and the last one out removes it" {
    ana = person_for("ana at t7.example");
    ben = person_for("ben at t7.example");
    t = new_trip(ana, "Oslo", "NOK");
    join_by_code(ben, t.code);
    id = jid(t);
    leave(ben, t);
    assert trips_of(ben) == [];
    assert [p.user for p in members_of(t)] == ["ana at t7.example"];
    leave(ana, t);
    assert jobj(id) is None;
}

def trio(tag: str) -> Trip {
    ana = person_for(f"ana at {tag}.example");
    t = new_trip(ana, "Lisbon 2027", "EUR");
    join_by_code(person_for(f"ben at {tag}.example"), t.code);
    join_by_code(person_for(f"cy at {tag}.example"), t.code);
    return t;
}

def refused(f: Callable[[], None]) -> bool {
    try {
        f();
    } except RemoteRejected {
        return True;
    }
    return False;
}

test "an equal share of 10.00 among three is 3.34, 3.33 and 3.33, and the balances add up to zero" {
    t = trio("e1");
    (ana, ben, cy) = ("ana at e1.example", "ben at e1.example", "cy at e1.example");
    x = add_expense(t, "Dinner", "10.00", ana, [ana, ben, cy], {});
    assert [c for (_, c) in shares_of(x)] == [334, 333, 333];
    b = balances_of(t);
    assert b == {ana: 666, ben: -333, cy: -333};
    assert sum(b.values()) == 0;
    k = tallies_of(t);
    assert k[ana].paid == 1000 and k[ana].owes == 334;
}

test "an expense may be shared by some members only" {
    t = trio("e2");
    (ana, ben, cy) = ("ana at e2.example", "ben at e2.example", "cy at e2.example");
    add_expense(t, "Taxi", "7.01", cy, [ben, cy], {});
    assert balances_of(t) == {ana: 0, ben: -351, cy: 351};
}

test "exact shares must add up to the amount" {
    t = trio("e3");
    (ana, ben, cy) = ("ana at e3.example", "ben at e3.example", "cy at e3.example");
    assert refused(
        lambda { add_expense(t, "Hotel", "100", ana, [], {ana: "50", ben: "30", cy: "10"}); }
    );
    x = add_expense(t, "Hotel", "100", ana, [], {ana: "50", ben: "30.5", cy: "19.50"});
    assert x.exact;
    assert [c for (_, c) in shares_of(x)] == [5000, 3050, 1950];
    assert balances_of(t) == {ana: 5000, ben: -3050, cy: -1950};
    assert len(expenses_of(t)) == 1;
}

test "a wrong expense changes nothing" {
    t = trio("e4");
    (ana, ben) = ("ana at e4.example", "ben at e4.example");
    stranger = person_for("eve at e4.example").user;
    assert refused(lambda { add_expense(t, "", "5", ana, [ana], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "0", ana, [ana], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "5.555", ana, [ana], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "5", stranger, [ana], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "5", ana, [ana, stranger], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "5", ana, [], {}); });
    assert refused(lambda { add_expense(t, "Lunch", "5", ana, [], {stranger: "5"}); });
    assert expenses_of(t) == [];
    assert all([v == 0 for v in balances_of(t).values()]);
}

test "any member edits or deletes an expense, and the balances follow" {
    t = trio("e5");
    (ana, ben, cy) = ("ana at e5.example", "ben at e5.example", "cy at e5.example");
    x = add_expense(t, "Museum", "30", ana, [ana, ben, cy], {});
    edit_expense(t, jid(x), "Museum tickets", "12.00", ben, [ana, ben], {});
    assert x.what == "Museum tickets";
    assert balances_of(t) == {ana: -600, ben: 600, cy: 0};
    assert payer_of(x).user == ben;
    delete_expense(t, jid(x));
    assert expenses_of(t) == [];
    assert balances_of(t) == {ana: 0, ben: 0, cy: 0};
}

test "expenses are listed newest first" {
    t = trio("e6");
    ana = "ana at e6.example";
    for what in ["first", "second", "third"] {
        add_expense(t, what, "1", ana, [ana], {});
    }
    assert [x.what for x in expenses_of(t)] == ["third", "second", "first"];
}

test "a stranger can neither reach a trip's expenses nor change them" {
    t = trio("e7");
    ana = "ana at e7.example";
    x = add_expense(t, "Wine", "9", ana, [ana], {});
    eve = person_for("eve at e7.example");
    assert refused(lambda { trip_for(eve, jid(t)); });
    other = new_trip(eve, "Elsewhere", "EUR");
    assert refused(
        lambda { edit_expense(other, jid(x), "Mine now", "1", eve.user, [eve.user], {}); }
    );
    assert refused(lambda { delete_expense(other, jid(x)); });
    assert x.what == "Wine" and x.amount == 900;
}

test "the balances add up to zero after many uneven expenses" {
    t = trio("e8");
    users = [q.user for q in members_of(t)];
    amounts = ["0.01", "0.02", "10", "33.33", "1.01", "99.99", "7.77", "100.00", "0.10", "5.05"];
    for (i, a) in enumerate(amounts) {
        among = users[:1 + i % 3];
        add_expense(t, f"item {i}", a, users[i % 3], among, {});
        assert sum(balances_of(t).values()) == 0;
    }
}

test "a member with a balance cannot leave; once it is zero they can" {
    t = trio("e9");
    (ana, ben) = ("ana at e9.example", "ben at e9.example");
    x = add_expense(t, "Snacks", "4", ana, [ana, ben], {});
    assert refused(lambda { leave(person_for(ben), t); });
    delete_expense(t, jid(x));
    leave(person_for(ben), t);
    assert trips_of(person_for(ben)) == [];
}

test "a payment changes the balances as an expense does" {
    t = trio("p1");
    (ana, ben, cy) = ("ana at p1.example", "ben at p1.example", "cy at p1.example");
    add_expense(t, "Dinner", "30", ana, [ana, ben, cy], {});
    add_payment(t, ben, ana, "10");
    k = tallies_of(t);
    assert (k[ben].paid, k[ben].owes) == (1000, 1000);
    assert (k[ana].paid, k[ana].owes) == (3000, 2000);
    assert balances_of(t) == {ana: 1000, ben: 0, cy: -1000};
    assert settle_plan(t) == [(cy, ana, 1000)];
}

test "paying the settle-up plan brings every balance to zero" {
    t = trio("p2");
    users = [q.user for q in members_of(t)];
    dee = person_for("dee at p2.example");
    join_by_code(dee, t.code);
    users.append(dee.user);
    add_expense(t, "Flat", "412.37", users[0], users, {});
    add_expense(t, "Car", "120.10", users[1], users[1:], {});
    add_expense(t, "Boat", "77", users[3], [], {users[0]: "20", users[2]: "57"});
    plan = settle_plan(t);
    assert 0 < len(plan) <= len(users) - 1;
    for (a, b, c) in plan {
        add_payment(t, a, b, money_text(c));
    }
    assert all([v == 0 for v in balances_of(t).values()]);
    assert settle_plan(t) == [];
}

test "a payment needs two different members and an amount" {
    t = trio("p3");
    (ana, ben) = ("ana at p3.example", "ben at p3.example");
    eve = person_for("eve at p3.example").user;
    assert refused(lambda { add_payment(t, ana, ana, "5"); });
    assert refused(lambda { add_payment(t, ana, ben, "0"); });
    assert refused(lambda { add_payment(t, ana, eve, "5"); });
    assert refused(lambda { add_payment(t, eve, ana, "5"); });
    assert payments_of(t) == [];
}

test "a payment can be deleted, but only from its own trip" {
    t = trio("p4");
    (ana, ben) = ("ana at p4.example", "ben at p4.example");
    y = add_payment(t, ben, ana, "12.50");
    other = new_trip(person_for(ana), "Other", "EUR");
    assert refused(lambda { delete_payment(other, jid(y)); });
    assert balances_of(t)[ben] == 1250;
    delete_payment(t, jid(y));
    assert balances_of(t)[ben] == 0;
}

test "a member who owes more than 20.00 is reminded once a day, in words" {
    t = trio("r1");
    (ana, ben, cy) = ("ana at r1.example", "ben at r1.example", "cy at r1.example");
    add_expense(t, "Flat", "102.30", ana, [ana, ben, cy], {});
    assert remind_debtors("2027-05-01") == 2;
    assert remind_debtors("2027-05-01") == 0;
    texts = [r.text for r in reminders_of(person_for(ben))];
    assert texts == ["You owe 34.10 in Lisbon 2027"];
    assert reminders_of(person_for(ana)) == [];
}

test "owing exactly 20.00 sends no reminder" {
    t = trio("r2");
    (ana, ben) = ("ana at r2.example", "ben at r2.example");
    add_expense(t, "Tickets", "20", ana, [ben], {});
    assert remind_debtors("2027-05-01") == 0;
    add_payment(t, ana, ben, "0.01");
    assert remind_debtors("2027-05-01") == 1;
    assert reminders_of(person_for(ben))[0].text == "You owe 20.01 in Lisbon 2027";
}

test "a reminder stays until it is dismissed, and only its owner can dismiss it" {
    t = trio("r3");
    (ana, ben) = ("ana at r3.example", "ben at r3.example");
    add_expense(t, "Car", "50", ana, [ben], {});
    remind_debtors("2027-05-01");
    add_payment(t, ben, ana, "50");
    r = reminders_of(person_for(ben))[0];
    assert refused(lambda { dismiss(person_for(ana), jid(r)); });
    assert len(reminders_of(person_for(ben))) == 1;
    dismiss(person_for(ben), jid(r));
    assert reminders_of(person_for(ben)) == [];
}

test "the next day's reminder replaces the one not yet dismissed" {
    t = trio("r4");
    (ana, ben) = ("ana at r4.example", "ben at r4.example");
    add_expense(t, "Car", "50", ana, [ben], {});
    remind_debtors("2027-05-01");
    add_expense(t, "Fuel", "10", ana, [ben], {});
    assert remind_debtors("2027-05-02") == 1;
    assert [r.text for r in reminders_of(person_for(ben))] == ["You owe 60.00 in Lisbon 2027"];
}
