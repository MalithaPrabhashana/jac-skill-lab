test "an email and its account name map back and forth" {
    for address in ["ana@example.com", "b-o+trips@x.org", "Ünal@mail.de"] {
        acct = account_for(address);
        assert email_of(acct) == address.lower(), acct;
    }
    assert account_for("a-b@x.com") != account_for("a@b-x.com");
}

test "the creator is a trip's first member" {
    t = new_trip("u.ana", "Lisbon 2027", "eur");
    assert t.currency == "EUR";
    assert len(t.code) == 6;
    assert [p.account for p in members_of(t)] == ["u.ana"];
    home = home_of("u.ana");
    assert [c.name for c in home.trips] == ["Lisbon 2027"];
}

test "an invite code lets someone join, once" {
    t = new_trip("u.ana", "Lisbon 2027", "EUR");
    joined = join_by_code("u.ben", t.code.lower());
    assert jid(joined) == jid(t);
    join_by_code("u.ben", t.code);
    assert [p.account for p in members_of(t)] == ["u.ana", "u.ben"];
}

test "a wrong invite code joins nothing" {
    new_trip("u.ana", "Lisbon 2027", "EUR");
    try {
        join_by_code("u.ben", "NOPE99");
        assert False, "joined with a wrong code";
    } except RemoteRejected {}
    assert home_of("u.ben").trips == [];
}

test "a person sees only the trips they are a member of" {
    t = new_trip("u.ana", "Lisbon 2027", "EUR");
    new_trip("u.ben", "Porto", "EUR");
    assert [c.name for c in home_of("u.ana").trips] == ["Lisbon 2027"];
    assert [c.name for c in home_of("u.ben").trips] == ["Porto"];
    try {
        view_of("u.ben", jid(t));
        assert False, "an outsider saw the trip";
    } except RemoteRejected {}
}

test "an outsider cannot leave or open a trip by its id" {
    t = new_trip("u.ana", "Lisbon 2027", "EUR");
    try {
        leave("u.eve", jid(t));
        assert False, "an outsider changed the trip";
    } except RemoteRejected {}
    try {
        trip_of("u.eve", "0" * 32);
        assert False, "a made-up id opened a trip";
    } except RemoteRejected {}
}

test "a member with a zero balance can leave" {
    t = new_trip("u.ana", "Lisbon 2027", "EUR");
    join_by_code("u.ben", t.code);
    leave("u.ben", jid(t));
    assert [p.account for p in members_of(t)] == ["u.ana"];
    assert home_of("u.ben").trips == [];
}

test "a trip needs a name and a known currency" {
    try {
        new_trip("u.ana", "   ", "EUR");
        assert False, "a nameless trip";
    } except RemoteRejected {}
    try {
        new_trip("u.ana", "Rome", "XYZ");
        assert False, "an unknown currency";
    } except RemoteRejected {}
}

def trio -> Trip {
    t = new_trip("u.ana", "Lisbon 2027", "EUR");
    join_by_code("u.ben", t.code);
    join_by_code("u.cy", t.code);
    return t;
}

def ids(t: Trip) -> list[str] {
    return [jid(p) for p in members_of(t)];
}

def balances(t: Trip) -> list[int] {
    sums = tallies(t);
    return [sums[i].balance() for i in ids(t)];
}

test "an expense shared equally by three splits 10.00 into 3.34, 3.33 and 3.33" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, [a, b, c], {});
    v = view_of("u.ben", jid(t));
    assert [s.amount for s in v.entries[0].shares] == ["3.34", "3.33", "3.33"];
    assert balances(t) == [666, -333, -333];
    assert sum(balances(t)) == 0;
}

test "an expense can be shared by some of the members" {
    t = trio();
    (a, b) = (ids(t)[0], ids(t)[1]);
    save_expense("u.cy", jid(t), "", "Taxi", "25", b, [a, b], {});
    assert balances(t) == [-1250, 1250, 0];
}

test "exact shares must add up to the amount" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    try {
        save_expense(
            "u.ana", jid(t), "", "Hotel", "100", a, [a, b, c], {a: "50", b: "30", c: "19.99"}
        );
        assert False, "accepted shares that miss a cent";
    } except RemoteRejected {}
    save_expense("u.ana", jid(t), "", "Hotel", "100", a, [a, b, c], {a: "50", b: "30", c: "20"});
    assert balances(t) == [5000, -3000, -2000];
}

test "balances always add up to zero" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    who = [a, b, c];
    for i in range(1, 40) {
        payer = who[i % 3];
        sharers = who[:(i % 3) + 1];
        save_expense(
            "u.ana", jid(t), "", f"Thing {i}", show_cents(i * 137 + 1), payer, sharers, {}
        );
        assert sum(balances(t)) == 0, f"after expense {i}";
    }
}

test "any member can edit an expense, and its shares are replaced" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    e = save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, [a, b, c], {});
    save_expense("u.cy", jid(t), jid(e), "Dinner and wine", "12.00", b, [a, b], {});
    v = view_of("u.ana", jid(t));
    assert len(v.entries) == 1;
    assert v.entries[0].what == "Dinner and wine";
    assert v.entries[0].payer_id == b;
    assert balances(t) == [-600, 600, 0];
}

test "any member can delete an expense" {
    t = trio();
    a = ids(t)[0];
    e = save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, ids(t), {});
    drop_entry("u.ben", jid(t), jid(e));
    assert view_of("u.ana", jid(t)).entries == [];
    assert balances(t) == [0, 0, 0];
}

test "expenses are listed newest first" {
    t = trio();
    a = ids(t)[0];
    for label in ["first", "second", "third"] {
        save_expense("u.ana", jid(t), "", label, "1", a, [a], {});
    }
    assert [e.what for e in view_of("u.ana", jid(t)).entries] == ["third", "second", "first"];
}

test "an outsider cannot add, edit or delete a trip's expenses" {
    t = trio();
    a = ids(t)[0];
    e = save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, [a], {});
    try {
        save_expense("u.eve", jid(t), "", "Sneaky", "5", a, [a], {});
        assert False, "an outsider added an expense";
    } except RemoteRejected {}
    try {
        save_expense("u.eve", jid(t), jid(e), "Sneaky", "5", a, [a], {});
        assert False, "an outsider edited an expense";
    } except RemoteRejected {}
    try {
        drop_entry("u.eve", jid(t), jid(e));
        assert False, "an outsider deleted an expense";
    } except RemoteRejected {}
    assert [x.what for x in view_of("u.ana", jid(t)).entries] == ["Dinner"];
}

test "an expense of another trip cannot be changed through mine" {
    t = trio();
    mine = new_trip("u.eve", "Elsewhere", "EUR");
    a = ids(t)[0];
    e = save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, [a], {});
    me = jid(members_of(mine)[0]);
    try {
        save_expense("u.eve", jid(mine), jid(e), "Hijack", "1", me, [me], {});
        assert False, "edited another trip's expense";
    } except RemoteRejected {}
    try {
        drop_entry("u.eve", jid(mine), jid(e));
        assert False, "deleted another trip's expense";
    } except RemoteRejected {}
}

test "the payer and everyone sharing must be members" {
    t = trio();
    other = new_trip("u.eve", "Elsewhere", "EUR");
    eve = jid(members_of(other)[0]);
    a = ids(t)[0];
    try {
        save_expense("u.ana", jid(t), "", "Dinner", "10", eve, [a], {});
        assert False, "an outsider paid";
    } except RemoteRejected {}
    try {
        save_expense("u.ana", jid(t), "", "Dinner", "10", a, [a, eve], {});
        assert False, "an outsider shared";
    } except RemoteRejected {}
}

test "an expense needs a description, an amount above zero and someone to share it" {
    t = trio();
    a = ids(t)[0];
    for (what, amount, sharers) in [
        ("", "1", [a]),
        ("Lunch", "0", [a]),
        ("Lunch", "abc", [a]),
        ("Lunch", "5", []),
    ] {
        try {
            save_expense("u.ana", jid(t), "", what, amount, a, sharers, {});
            assert False, f"accepted {what!r} {amount!r}";
        } except RemoteRejected {}
    }
}

test "a member who owes cannot leave until settled" {
    t = trio();
    (a, b) = (ids(t)[0], ids(t)[1]);
    save_expense("u.ana", jid(t), "", "Taxi", "20", a, [a, b], {});
    try {
        leave("u.ben", jid(t));
        assert False, "left while owing";
    } except RemoteRejected {}
    assert len(members_of(t)) == 3;
    leave("u.cy", jid(t));
    assert len(members_of(t)) == 2;
}

test "a payment changes balances as an expense does" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    save_expense("u.ana", jid(t), "", "Dinner", "10.00", a, [a, b, c], {});
    record_payment("u.ben", jid(t), b, a, "3.33");
    assert balances(t) == [333, 0, -333];
    v = view_of("u.ana", jid(t));
    assert [(m.paid, m.share, m.balance) for m in v.members] == [
        ("10.00", "6.67", "3.33"),
        ("3.33", "3.33", "0.00"),
        ("0.00", "3.33", "-3.33"),
    ];
    assert v.entries[0].kind == "payment";
}

test "the settle-up list gives the fewest payments, and recording them settles the trip" {
    t = trio();
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    save_expense("u.ana", jid(t), "", "Hotel", "90", a, [a, b, c], {});
    save_expense("u.ben", jid(t), "", "Car", "30", b, [a, b, c], {});
    plan = view_of("u.cy", jid(t)).settle;
    assert [(p.from_name, p.to_name, p.amount) for p in plan] == [
        ("ben", "ana", "10.00"),
        ("cy", "ana", "40.00"),
    ]
        or [(p.from_name, p.to_name, p.amount) for p in plan] == [
            ("cy", "ana", "40.00"),
            ("ben", "ana", "10.00"),
        ];
    for p in plan {
        record_payment("u.cy", jid(t), p.from_id, p.to_id, p.amount);
    }
    assert balances(t) == [0, 0, 0];
    assert view_of("u.ana", jid(t)).settle == [];
}

test "a payment goes between two members of the trip" {
    t = trio();
    (a, b) = (ids(t)[0], ids(t)[1]);
    other = new_trip("u.eve", "Elsewhere", "EUR");
    eve = jid(members_of(other)[0]);
    for (f, to, amount) in [(a, a, "5"), (a, eve, "5"), (eve, a, "5"), (a, b, "0"), (a, b, "x")] {
        try {
            record_payment("u.ana", jid(t), f, to, amount);
            assert False, f"accepted {amount!r}";
        } except RemoteRejected {}
    }
    assert balances(t) == [0, 0, 0];
}

test "an outsider cannot record a payment or see the settle-up list" {
    t = trio();
    (a, b) = (ids(t)[0], ids(t)[1]);
    try {
        record_payment("u.eve", jid(t), a, b, "5");
        assert False, "an outsider recorded a payment";
    } except RemoteRejected {}
    try {
        view_of("u.eve", jid(t));
        assert False, "an outsider saw the trip";
    } except RemoteRejected {}
}

def owing(t: Trip, amount: str) -> Trip {
    (a, b, c) = (ids(t)[0], ids(t)[1], ids(t)[2]);
    save_expense("u.ana", jid(t), "", "Hotel", amount, a, [b, c], {});
    return t;
}

test "a member who owes more than 20.00 gets a reminder on their home page" {
    t = owing(trio(), "68.20");
    assert send_reminders("2027-05-01") == 2;
    notes = home_of("u.ben").reminders;
    assert [n.text for n in notes] == ["You owe 34.10 in Lisbon 2027"];
    assert notes[0].trip_id == jid(t);
    assert home_of("u.ana").reminders == [];
}

test "owing exactly 20.00 brings no reminder" {
    owing(trio(), "40.00");
    assert send_reminders("2027-05-01") == 0;
    assert home_of("u.ben").reminders == [];
}

test "a reminder is sent once a day and stays until dismissed" {
    owing(trio(), "68.20");
    send_reminders("2027-05-01");
    assert send_reminders("2027-05-01") == 0;
    assert len(home_of("u.ben").reminders) == 1;
    dismiss("u.ben", home_of("u.ben").reminders[0].id);
    assert home_of("u.ben").reminders == [];
    assert len(home_of("u.cy").reminders) == 1;
    assert send_reminders("2027-05-01") == 0;
    assert home_of("u.ben").reminders == [];
    assert send_reminders("2027-05-02") == 2;
    assert len(home_of("u.ben").reminders) == 1;
    assert len(home_of("u.cy").reminders) == 1;
}

test "nobody can dismiss someone else's reminder" {
    owing(trio(), "68.20");
    send_reminders("2027-05-01");
    note = home_of("u.ben").reminders[0];
    try {
        dismiss("u.cy", note.id);
        assert False, "dismissed another person's reminder";
    } except RemoteRejected {}
    assert len(home_of("u.ben").reminders) == 1;
}
