test "the creator of a trip is its first member" {
    trip = new_trip("ana~ex.com", "Lisbon 2027", "eur");
    view = view_trip("ana~ex.com", jid(trip));
    assert view.name == "Lisbon 2027";
    assert view.currency == "EUR";
    assert [m.email for m in view.members] == ["ana@ex.com"];
    assert view.members[0].me;
    assert len(view.code) == 8;
}

test "a trip needs a name and a three-letter currency" {
    for (name, cur) in [("", "EUR"), ("Rome", "EU"), ("Rome", "12$")] {
        try {
            new_trip("ana~ex.com", name, cur);
            assert False, f"{name!r} {cur!r} was taken";
        } except RemoteRejected {}
    }
}

test "anyone with the invite code joins, once" {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    joined = join_by_code("ben~ex.com", trip.code.lower());
    assert jid(joined) == jid(trip);
    join_by_code("ben~ex.com", trip.code);
    view = view_trip("ben~ex.com", jid(trip));
    assert [m.email for m in view.members] == ["ana@ex.com", "ben@ex.com"];
}

test "a wrong invite code joins nothing" {
    new_trip("ana~ex.com", "Lisbon", "EUR");
    try {
        join_by_code("ben~ex.com", "NOPE0000");
        assert False, "joined with a wrong code";
    } except RemoteRejected {}
    assert trips_of("ben~ex.com") == [];
}

test "a person sees only the trips they are a member of" {
    mine = new_trip("ana~ex.com", "Lisbon", "EUR");
    theirs = new_trip("cy~ex.com", "Oslo", "NOK");
    assert [t.name for t in trips_of("ana~ex.com")] == ["Lisbon"];
    assert [t.name for t in trips_of("cy~ex.com")] == ["Oslo"];
    try {
        view_trip("ana~ex.com", jid(theirs));
        assert False, "saw a trip of someone else";
    } except RemoteRejected {}
    try {
        leave("cy~ex.com", jid(mine));
        assert False, "left a trip they were never in";
    } except RemoteRejected {}
}

test "an id that is no trip is refused" {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    me = person_for("ana~ex.com");
    for bad in ["", "nothing", jid(me)] {
        try {
            view_trip("ana~ex.com", bad);
            assert False, f"{bad!r} was taken for a trip";
        } except RemoteRejected {}
    }
    assert view_trip("ana~ex.com", jid(trip)).name == "Lisbon";
}

test "a member with a zero balance can leave, and then sees it no more" {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    join_by_code("ben~ex.com", trip.code);
    leave("ben~ex.com", jid(trip));
    assert trips_of("ben~ex.com") == [];
    try {
        view_trip("ben~ex.com", jid(trip));
        assert False, "a former member still sees the trip";
    } except RemoteRejected {}
    assert [m.email for m in view_trip("ana~ex.com", jid(trip)).members] == ["ana@ex.com"];
}

def trio -> list[str] {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    join_by_code("ben~ex.com", trip.code);
    join_by_code("cy~ex.com", trip.code);
    view = view_trip("ana~ex.com", jid(trip));
    return [jid(trip)] + [m.id for m in view.members];
}

def balances(user: str, trip_id: str) -> list[int] {
    return [m.balance for m in view_trip(user, trip_id).members];
}

test "an expense shared equally splits to the cent, the first members taking the odd cents" {
    ids = trio();
    record_expense("ben~ex.com", ids[0], "Dinner", "10.00", ids[1], [ids[3], ids[1], ids[2]], []);
    view = view_trip("cy~ex.com", ids[0]);
    x = view.expenses[0];
    assert x.cents == 1000;
    assert x.payer_email == "ana@ex.com";
    assert x.split == "equal";
    assert [(s.email, s.cents) for s in x.shares] == [
        ("ana@ex.com", 334),
        ("ben@ex.com", 333),
        ("cy@ex.com", 333),
    ];
    assert balances("ana~ex.com", ids[0]) == [666, -333, -333];
}

test "an expense shared by some members leaves the others out" {
    ids = trio();
    record_expense("ana~ex.com", ids[0], "Taxi", "25", ids[2], [ids[1], ids[2]], []);
    assert balances("ana~ex.com", ids[0]) == [-1250, 1250, 0];
}

test "exact shares are kept as given, and must add up to the amount" {
    ids = trio();
    record_expense(
        "ana~ex.com",
        ids[0],
        "Hotel",
        "100",
        ids[1],
        [ids[1], ids[2], ids[3]],
        ["50", "30.01", "19.99"],
    );
    x = view_trip("ana~ex.com", ids[0]).expenses[0];
    assert x.split == "exact";
    assert [s.cents for s in x.shares] == [5000, 3001, 1999];
    assert balances("ana~ex.com", ids[0]) == [5000, -3001, -1999];
    for parts in [["50", "30", "19.99"], ["50", "30", "20.01"], ["100", "0", "0"], ["50", "50"]] {
        try {
            record_expense(
                "ana~ex.com", ids[0], "Hotel", "100", ids[1], [ids[1], ids[2], ids[3]], parts
            );
            assert False, f"{parts} was taken";
        } except RemoteRejected {}
    }
    assert len(view_trip("ana~ex.com", ids[0]).expenses) == 1;
}

test "an expense needs a reason, an amount, a member who paid and members who share it" {
    ids = trio();
    outsider = jid(person_for("dan~ex.com"));
    cases = [
        ("", "10", ids[1], [ids[1]]),
        ("Food", "0", ids[1], [ids[1]]),
        ("Food", "-3", ids[1], [ids[1]]),
        ("Food", "ten", ids[1], [ids[1]]),
        ("Food", "1.005", ids[1], [ids[1]]),
        ("Food", "10", outsider, [ids[1]]),
        ("Food", "10", ids[1], [outsider]),
        ("Food", "10", ids[1], []),
        ("Food", "10", ids[1], [ids[2], ids[2]]),
    ];
    for (what, amount, payer, sharers) in cases {
        try {
            record_expense("ana~ex.com", ids[0], what, amount, payer, sharers, []);
            assert False, f"{what!r} {amount!r} was taken";
        } except RemoteRejected {}
    }
    assert view_trip("ana~ex.com", ids[0]).expenses == [];
}

test "the trip lists its expenses newest first" {
    ids = trio();
    for what in ["first", "second", "third"] {
        record_expense("ana~ex.com", ids[0], what, "3", ids[1], [ids[1], ids[2]], []);
    }
    assert [x.what for x in view_trip("ben~ex.com", ids[0]).expenses] == [
        "third",
        "second",
        "first",
    ];
}

test "any member can edit or delete an expense" {
    ids = trio();
    x = record_expense("ana~ex.com", ids[0], "Lunch", "30", ids[1], [ids[1], ids[2], ids[3]], []);
    change_expense(
        "cy~ex.com", jid(x), "Lunch and wine", "45", ids[2], [ids[1], ids[2]], ["15", "30"]
    );
    view = view_trip("ana~ex.com", ids[0]);
    assert view.expenses[0].what == "Lunch and wine";
    assert view.expenses[0].payer_email == "ben@ex.com";
    assert balances("ana~ex.com", ids[0]) == [-1500, 1500, 0];
    drop_expense("ben~ex.com", jid(x));
    assert view_trip("ana~ex.com", ids[0]).expenses == [];
    assert balances("ana~ex.com", ids[0]) == [0, 0, 0];
}

test "a person cannot add, edit, delete or see an expense of a trip they are not a member of" {
    ids = trio();
    x = record_expense("ana~ex.com", ids[0], "Lunch", "30", ids[1], [ids[1], ids[2]], []);
    new_trip("dan~ex.com", "Elsewhere", "EUR");
    dan = jid(person_for("dan~ex.com"));
    try {
        record_expense("dan~ex.com", ids[0], "Sneaky", "5", dan, [dan], []);
        assert False, "an outsider added an expense";
    } except RemoteRejected {}
    try {
        change_expense("dan~ex.com", jid(x), "Mine now", "1", ids[1], [ids[1]], []);
        assert False, "an outsider edited an expense";
    } except RemoteRejected {}
    try {
        drop_expense("dan~ex.com", jid(x));
        assert False, "an outsider deleted an expense";
    } except RemoteRejected {}
    try {
        find_expense("dan~ex.com", jid(x));
        assert False, "an outsider found an expense";
    } except RemoteRejected {}
    view = view_trip("ana~ex.com", ids[0]);
    assert [e.what for e in view.expenses] == ["Lunch"];
    assert view.expenses[0].cents == 3000;
}

test "balances always add up to zero" {
    ids = trio();
    people = ids[1:];
    rng = random.Random(7);
    for i in range(60) {
        sharers = [p for p in people if rng.random() < 0.7] or [people[0]];
        amount = fmt_cents(rng.randint(1, 50000));
        record_expense("ana~ex.com", ids[0], f"thing {i}", amount, rng.choice(people), sharers, []);
        assert sum(balances("ana~ex.com", ids[0])) == 0, f"after {i + 1} expenses";
    }
}

test "a member whose balance is not zero cannot leave" {
    ids = trio();
    record_expense("ana~ex.com", ids[0], "Fuel", "9", ids[1], [ids[1], ids[2]], []);
    try {
        leave("ben~ex.com", ids[0]);
        assert False, "left owing money";
    } except RemoteRejected {}
    leave("cy~ex.com", ids[0]);
    assert len(view_trip("ana~ex.com", ids[0]).members) == 2;
}

test "an expense of someone who has left can no longer change" {
    ids = trio();
    x = record_expense("ana~ex.com", ids[0], "Fuel", "10", ids[1], [ids[1], ids[3]], []);
    record_expense("ana~ex.com", ids[0], "Back", "5", ids[3], [ids[1]], []);
    leave("cy~ex.com", ids[0]);
    try {
        drop_expense("ana~ex.com", jid(x));
        assert False, "changed what a former member shared";
    } except RemoteRejected {}
    assert sum(balances("ana~ex.com", ids[0])) == 0;
}

test "each member's paid, owes and balance" {
    ids = trio();
    record_expense("ana~ex.com", ids[0], "Dinner", "10.00", ids[1], [ids[1], ids[2], ids[3]], []);
    record_expense("ana~ex.com", ids[0], "Taxi", "6", ids[2], [ids[2], ids[3]], []);
    view = view_trip("ana~ex.com", ids[0]);
    assert [(m.paid, m.share, m.balance) for m in view.members] == [
        (1000, 334, 666),
        (600, 633, -33),
        (0, 633, -633),
    ];
}

test "a payment changes balances as an expense does" {
    ids = trio();
    record_expense("ana~ex.com", ids[0], "Dinner", "30", ids[1], [ids[1], ids[2], ids[3]], []);
    record_payment("cy~ex.com", ids[0], ids[3], ids[1], "10");
    view = view_trip("ben~ex.com", ids[0]);
    assert [(m.paid, m.share, m.balance) for m in view.members] == [
        (3000, 2000, 1000),
        (0, 1000, -1000),
        (1000, 1000, 0),
    ];
    assert [(p.from_email, p.to_email, p.cents) for p in view.payments] == [
        ("cy@ex.com", "ana@ex.com", 1000),
    ];
    assert sum([m.balance for m in view.members]) == 0;
}

test "the settle-up list is the fewest payments, and recording it settles everyone" {
    ids = trio();
    record_expense("ana~ex.com", ids[0], "Dinner", "10.00", ids[1], [ids[1], ids[2], ids[3]], []);
    record_expense("ana~ex.com", ids[0], "Taxi", "6", ids[2], [ids[2], ids[3]], []);
    view = view_trip("ana~ex.com", ids[0]);
    assert [(t.from_email, t.to_email, t.cents) for t in view.settle] == [
        ("cy@ex.com", "ana@ex.com", 633),
        ("ben@ex.com", "ana@ex.com", 33),
    ];
    for t in view.settle {
        record_payment("ben~ex.com", ids[0], t.from_id, t.to_id, fmt_cents(t.cents));
    }
    after = view_trip("ana~ex.com", ids[0]);
    assert [m.balance for m in after.members] == [0, 0, 0];
    assert after.settle == [];
    leave("cy~ex.com", ids[0]);
}

test "a payment goes from one member to another, for more than zero" {
    ids = trio();
    outsider = jid(person_for("dan~ex.com"));
    for (a, b, amount) in [
        (ids[1], ids[1], "5"),
        (ids[1], ids[2], "0"),
        (ids[1], ids[2], "x"),
        (ids[1], outsider, "5"),
        (outsider, ids[1], "5"),
    ] {
        try {
            record_payment("ana~ex.com", ids[0], a, b, amount);
            assert False, f"{amount} from {a} to {b} was taken";
        } except RemoteRejected {}
    }
    assert view_trip("ana~ex.com", ids[0]).payments == [];
}

test "a person cannot record, delete or see a payment of a trip they are not a member of" {
    ids = trio();
    pay = record_payment("ana~ex.com", ids[0], ids[2], ids[1], "5");
    new_trip("dan~ex.com", "Elsewhere", "EUR");
    try {
        record_payment("dan~ex.com", ids[0], ids[2], ids[1], "5");
        assert False, "an outsider recorded a payment";
    } except RemoteRejected {}
    try {
        drop_payment("dan~ex.com", jid(pay));
        assert False, "an outsider deleted a payment";
    } except RemoteRejected {}
    try {
        find_payment("dan~ex.com", jid(pay));
        assert False, "an outsider found a payment";
    } except RemoteRejected {}
    assert len(view_trip("ana~ex.com", ids[0]).payments) == 1;
    drop_payment("cy~ex.com", jid(pay));
    assert view_trip("ana~ex.com", ids[0]).payments == [];
}

test "a trip's balances add up to zero and settle completely, with payments mixed in" {
    ids = trio();
    people = ids[1:];
    rng = random.Random(3);
    for i in range(40) {
        if rng.random() < 0.3 {
            (a, b) = (rng.choice(people), rng.choice(people));
            if a != b {
                record_payment("ben~ex.com", ids[0], a, b, fmt_cents(rng.randint(1, 9999)));
            }
        } else {
            sharers = [p for p in people if rng.random() < 0.6] or [people[1]];
            record_expense(
                "cy~ex.com",
                ids[0],
                f"thing {i}",
                fmt_cents(rng.randint(1, 30000)),
                rng.choice(people),
                sharers,
                [],
            );
        }
        view = view_trip("ana~ex.com", ids[0]);
        assert sum([m.balance for m in view.members]) == 0;
        assert len(view.settle) <= 2;
    }
    for t in view_trip("ana~ex.com", ids[0]).settle {
        record_payment("ana~ex.com", ids[0], t.from_id, t.to_id, fmt_cents(t.cents));
    }
    assert [m.balance for m in view_trip("ana~ex.com", ids[0]).members] == [0, 0, 0];
}

test "once a day, everyone who owes more than 20.00 in a trip is reminded" {
    trip = new_trip("ana~ex.com", "Lisbon 2027", "EUR");
    join_by_code("ben~ex.com", trip.code);
    join_by_code("cy~ex.com", trip.code);
    ids = [m.id for m in view_trip("ana~ex.com", jid(trip)).members];
    record_expense("ana~ex.com", jid(trip), "Hotel", "102.30", ids[0], ids, []);
    record_payment("cy~ex.com", jid(trip), ids[2], ids[0], "14.11");
    assert [m.balance for m in view_trip("ana~ex.com", jid(trip)).members] == [5409, -3410, -1999];
    assert daily_reminders("2027-05-01") == 1;
    assert [r.text for r in home_of("ben~ex.com").reminders] == ["You owe 34.10 in Lisbon 2027"];
    assert home_of("ben~ex.com").reminders[0].trip == jid(trip);
    assert home_of("ana~ex.com").reminders == [];
    assert home_of("cy~ex.com").reminders == [];
}

test "owing exactly 20.00 is no reminder" {
    trip = new_trip("ana~ex.com", "Rome", "EUR");
    join_by_code("ben~ex.com", trip.code);
    ids = [m.id for m in view_trip("ana~ex.com", jid(trip)).members];
    record_expense("ana~ex.com", jid(trip), "Train", "40", ids[0], ids, []);
    assert daily_reminders("2027-05-01") == 0;
    assert home_of("ben~ex.com").reminders == [];
    record_expense("ana~ex.com", jid(trip), "Gum", "0.02", ids[0], ids, []);
    assert remind_owing("2027-05-01") == 1;
}

test "the reminder runs once a day, and a new day's replaces an earlier one" {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    join_by_code("ben~ex.com", trip.code);
    ids = [m.id for m in view_trip("ana~ex.com", jid(trip)).members];
    record_expense("ana~ex.com", jid(trip), "Hotel", "100", ids[0], ids, []);
    assert daily_reminders("2027-05-01") == 1;
    record_expense("ana~ex.com", jid(trip), "Dinner", "20", ids[0], ids, []);
    assert daily_reminders("2027-05-01") == 0;
    assert [r.text for r in home_of("ben~ex.com").reminders] == ["You owe 50.00 in Lisbon"];
    assert daily_reminders("2027-05-02") == 1;
    assert [r.text for r in home_of("ben~ex.com").reminders] == ["You owe 60.00 in Lisbon"];
}

test "a reminder shows until its person dismisses it, and only they can" {
    trip = new_trip("ana~ex.com", "Lisbon", "EUR");
    join_by_code("ben~ex.com", trip.code);
    ids = [m.id for m in view_trip("ana~ex.com", jid(trip)).members];
    record_expense("ana~ex.com", jid(trip), "Hotel", "100", ids[0], ids, []);
    daily_reminders("2027-05-01");
    rid = home_of("ben~ex.com").reminders[0].id;
    try {
        dismiss("ana~ex.com", rid);
        assert False, "dismissed someone else's reminder";
    } except RemoteRejected {}
    assert len(home_of("ben~ex.com").reminders) == 1;
    dismiss("ben~ex.com", rid);
    assert home_of("ben~ex.com").reminders == [];
    daily_reminders("2027-05-02");
    assert [r.text for r in home_of("ben~ex.com").reminders] == ["You owe 50.00 in Lisbon"];
}
