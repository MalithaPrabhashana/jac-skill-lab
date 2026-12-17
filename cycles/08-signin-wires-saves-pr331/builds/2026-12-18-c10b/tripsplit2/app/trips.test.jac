import random;

def fresh -> Registry {
    return root ++> Registry();
}

def refused(work: Callable[[], None]) -> str {
    try {
        work();
    } except Problem as e {
        return str(e);
    }
    return "";
}

test "the creator of a trip is its first member, and it has an invite code" {
    reg = fresh();
    t = create_trip(reg, "ana~x.com", "  Lisbon   2027 ", "eur");
    assert t.name == "Lisbon 2027";
    assert t.currency == "EUR";
    assert len(t.code) == 6;
    assert t.member_count == 1;
    view = trip_view(reg, "ana~x.com", t.id);
    assert [m.user for m in view.members] == ["ana~x.com"];
    assert view.members[0].email == "ana@x.com" and view.members[0].name == "ana";
}

test "a trip needs a name and a three-letter currency" {
    reg = fresh();
    assert "name" in refused(lambda { create_trip(reg, "ana~x.com", "   ", "EUR"); });
    assert "currency" in refused(lambda { create_trip(reg, "ana~x.com", "Rome", "EURO"); });
    assert "currency" in refused(lambda { create_trip(reg, "ana~x.com", "Rome", "E1R"); });
}

test "anyone with the invite code joins, once" {
    reg = fresh();
    t = create_trip(reg, "ana~x.com", "Lisbon", "EUR");
    joined = join_trip(reg, "ben~x.com", " " + t.code.lower() + " ");
    assert joined.id == t.id;
    join_trip(reg, "ben~x.com", t.code);
    view = trip_view(reg, "ben~x.com", t.id);
    assert [m.user for m in view.members] == ["ana~x.com", "ben~x.com"];
    assert "invite code" in refused(lambda { join_trip(reg, "cy~x.com", "NOPE00"); });
    assert "invite code" in refused(lambda { join_trip(reg, "cy~x.com", ""); });
}

test "invite codes differ between trips" {
    reg = fresh();
    codes = {create_trip(reg, "ana~x.com", f"Trip {i}", "EUR").code for i in range(40)};
    assert len(codes) == 40;
}

test "a person sees only the trips they are a member of" {
    reg = fresh();
    a = create_trip(reg, "ana~x.com", "Lisbon", "EUR");
    b = create_trip(reg, "ben~x.com", "Oslo", "NOK");
    assert [t.name for t in trips_of(reg, "ana~x.com")] == ["Lisbon"];
    assert [t.name for t in trips_of(reg, "ben~x.com")] == ["Oslo"];
    assert trips_of(reg, "cy~x.com") == [];
    join_trip(reg, "ana~x.com", b.code);
    assert [t.name for t in trips_of(reg, "ana~x.com")] == ["Oslo", "Lisbon"];
}

test "a person cannot see a trip they are not a member of" {
    reg = fresh();
    a = create_trip(reg, "ana~x.com", "Lisbon", "EUR");
    assert "not a member" in refused(lambda { trip_view(reg, "eve~x.com", a.id); });
    assert "not a member" in refused(lambda { trip_view(reg, "eve~x.com", "0" * 32); });
    assert "not a member" in refused(lambda { trip_view(reg, "eve~x.com", "nonsense"); });
    assert "not a member" in refused(lambda { leave_trip(reg, "eve~x.com", a.id); });
}

test "a member with a zero balance leaves, and then no longer sees the trip" {
    reg = fresh();
    a = create_trip(reg, "ana~x.com", "Lisbon", "EUR");
    join_trip(reg, "ben~x.com", a.code);
    leave_trip(reg, "ben~x.com", a.id);
    assert trips_of(reg, "ben~x.com") == [];
    assert "not a member" in refused(lambda { trip_view(reg, "ben~x.com", a.id); });
    assert [m.user for m in trip_view(reg, "ana~x.com", a.id).members] == ["ana~x.com"];
    join_trip(reg, "ben~x.com", a.code);
    assert [m.user for m in trip_view(reg, "ana~x.com", a.id).members] == [
        "ana~x.com",
        "ben~x.com",
    ];
}

def trio(reg: Registry) -> str {
    t = create_trip(reg, "ana~x.com", "Lisbon 2027", "EUR");
    join_trip(reg, "ben~x.com", t.code);
    join_trip(reg, "cy~x.com", t.code);
    return t.id;
}

def all3 -> list[str] {
    return ["ana~x.com", "ben~x.com", "cy~x.com"];
}

def shares_by_user(e: ExpenseView) -> dict[str, str] {
    return {s.user: s.amount for s in e.shares};
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33, and the balances add up to zero" {
    reg = fresh();
    tid = trio(reg);
    view = add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Taxi", amount="10.00", payer="ana~x.com", sharers=all3()),
    );
    e = view.expenses[0];
    assert e.amount == "10.00" and e.payer == "ana~x.com" and not e.exact;
    assert [s.amount for s in e.shares] == ["3.34", "3.33", "3.33"];
    trip: Trip = jobj(tid);
    balances = trip_balances(trip);
    assert balances == {"ana~x.com": 666, "ben~x.com": -333, "cy~x.com": -333};
    assert sum(balances.values()) == 0;
}

test "an expense may be shared by only some members" {
    reg = fresh();
    tid = trio(reg);
    view = add_expense(
        reg,
        "ben~x.com",
        tid,
        ExpenseDraft(what="Wine", amount="9", payer="ben~x.com", sharers=["ben~x.com", "cy~x.com"]),
    );
    assert shares_by_user(view.expenses[0]) == {"ben~x.com": "4.50", "cy~x.com": "4.50"};
    trip: Trip = jobj(tid);
    assert trip_balances(trip) == {"ana~x.com": 0, "ben~x.com": 450, "cy~x.com": -450};
}

test "exact shares must add up to the amount" {
    reg = fresh();
    tid = trio(reg);
    bad = ExpenseDraft(
        what="Dinner",
        amount="30.00",
        payer="cy~x.com",
        sharers=all3(),
        exact=True,
        amounts={"ana~x.com": "10", "ben~x.com": "10", "cy~x.com": "9.99"},
    );
    assert "add up to 29.99, not 30.00"
        in refused(lambda { add_expense(reg, "cy~x.com", tid, bad); });
    good = ExpenseDraft(
        what="Dinner",
        amount="30.00",
        payer="cy~x.com",
        sharers=all3(),
        exact=True,
        amounts={"ana~x.com": "12.50", "ben~x.com": "7.50", "cy~x.com": "10"},
    );
    view = add_expense(reg, "cy~x.com", tid, good);
    assert view.expenses[0].exact;
    assert shares_by_user(view.expenses[0]) == {
        "ana~x.com": "12.50",
        "ben~x.com": "7.50",
        "cy~x.com": "10.00",
    };
    trip: Trip = jobj(tid);
    assert trip_balances(trip) == {"ana~x.com": -1250, "ben~x.com": -750, "cy~x.com": 2000};
}

test "an expense needs a purpose, an amount, a member who paid and members who share" {
    reg = fresh();
    tid = trio(reg);
    def draft(what: str, amount: str, payer: str, sharers: list[str]) -> ExpenseDraft {
        return ExpenseDraft(what=what, amount=amount, payer=payer, sharers=sharers);
    }
    assert "what"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft(" ", "5", "ana~x.com", all3())); }
        );
    assert "amount"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft("x", "abc", "ana~x.com", all3())); }
        );
    assert "two digits"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft("x", "1.005", "ana~x.com", all3())); }
        );
    assert "more than 0.00"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft("x", "0", "ana~x.com", all3())); }
        );
    assert "paid"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft("x", "5", "eve~x.com", all3())); }
        );
    assert "at least one"
        in refused(
            lambda { add_expense(reg, "ana~x.com", tid, draft("x", "5", "ana~x.com", [])); }
        );
    assert "member of the trip"
        in refused(
            lambda {
                add_expense(reg, "ana~x.com", tid, draft("x", "5", "ana~x.com", ["eve~x.com"]));
            },
        );
}

test "any member edits and deletes an expense, and the list is newest first" {
    reg = fresh();
    tid = trio(reg);
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="First", amount="6", payer="ana~x.com", sharers=all3()),
    );
    view = add_expense(
        reg,
        "ben~x.com",
        tid,
        ExpenseDraft(what="Second", amount="3", payer="ben~x.com", sharers=all3()),
    );
    assert [e.what for e in view.expenses] == ["Second", "First"];
    first = view.expenses[1];
    view = edit_expense(
        reg,
        "cy~x.com",
        first.id,
        ExpenseDraft(
            what="First, fixed", amount="9.00", payer="cy~x.com", sharers=["ana~x.com", "cy~x.com"]
        ),
    );
    assert [e.what for e in view.expenses] == ["Second", "First, fixed"];
    assert view.expenses[1].payer == "cy~x.com";
    assert shares_by_user(view.expenses[1]) == {"ana~x.com": "4.50", "cy~x.com": "4.50"};
    trip: Trip = jobj(tid);
    assert trip_balances(trip) == {"ana~x.com": -550, "ben~x.com": 200, "cy~x.com": 350};
    view = delete_expense(reg, "ben~x.com", view.expenses[0].id);
    assert [e.what for e in view.expenses] == ["First, fixed"];
    assert trip_balances(trip) == {"ana~x.com": -450, "ben~x.com": 0, "cy~x.com": 450};
}

test "a person cannot add, change or delete expenses of a trip they are not a member of" {
    reg = fresh();
    tid = trio(reg);
    view = add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Hotel", amount="90", payer="ana~x.com", sharers=all3()),
    );
    eid = view.expenses[0].id;
    create_trip(reg, "eve~x.com", "Elsewhere", "EUR");
    sneaky = ExpenseDraft(what="Mine now", amount="1", payer="ana~x.com", sharers=["ana~x.com"]);
    assert "not a member" in refused(lambda { add_expense(reg, "eve~x.com", tid, sneaky); });
    assert "not a member" in refused(lambda { edit_expense(reg, "eve~x.com", eid, sneaky); });
    assert "not a member" in refused(lambda { delete_expense(reg, "eve~x.com", eid); });
    assert "not a member" in refused(lambda { delete_expense(reg, "eve~x.com", tid); });
    after = trip_view(reg, "ana~x.com", tid);
    assert [e.what for e in after.expenses] == ["Hotel"];
    assert after.expenses[0].amount == "90.00";
}

test "a member with a balance cannot leave" {
    reg = fresh();
    tid = trio(reg);
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Taxi", amount="10", payer="ana~x.com", sharers=all3()),
    );
    assert "-3.33 EUR" in refused(lambda { leave_trip(reg, "ben~x.com", tid); });
    assert "6.66 EUR" in refused(lambda { leave_trip(reg, "ana~x.com", tid); });
    assert len(trip_view(reg, "ben~x.com", tid).members) == 3;
}

test "balances always add up to zero" {
    reg = fresh();
    tid = trio(reg);
    rng = random.Random(5);
    people = all3();
    for i in range(60) {
        sharers = [p for p in people if rng.random() < 0.7] or [people[i % 3]];
        add_expense(
            reg,
            people[i % 3],
            tid,
            ExpenseDraft(
                what=f"e{i}",
                amount=f"{rng.randint(1, 50000) / 100:.2f}",
                payer=rng.choice(people),
                sharers=sharers,
            ),
        );
        trip: Trip = jobj(tid);
        assert sum(trip_balances(trip).values()) == 0;
    }
}

test "each member's paid, owed and balance, and a settle-up list" {
    reg = fresh();
    t = create_trip(reg, "ana~x.com", "Lisbon", "EUR");
    join_trip(reg, "ben~x.com", t.code);
    view = add_expense(
        reg,
        "ben~x.com",
        t.id,
        ExpenseDraft(
            what="Tickets", amount="25.00", payer="ben~x.com", sharers=["ana~x.com", "ben~x.com"]
        ),
    );
    rows = {b.user: b for b in view.balances};
    assert (rows["ana~x.com"].paid, rows["ana~x.com"].owes, rows["ana~x.com"].balance)
        == ("0.00", "12.50", "-12.50");
    assert (rows["ben~x.com"].paid, rows["ben~x.com"].owes, rows["ben~x.com"].balance)
        == ("25.00", "12.50", "12.50");
    assert len(view.settle) == 1;
    s = view.settle[0];
    assert f"{s.from_name} pays {s.to_name} {s.amount}" == "ana pays ben 12.50";
}

test "a recorded payment changes the balances as an expense does, and settles the trip" {
    reg = fresh();
    tid = trio(reg);
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Hotel", amount="100.00", payer="ana~x.com", sharers=all3()),
    );
    view = add_expense(
        reg,
        "ben~x.com",
        tid,
        ExpenseDraft(what="Food", amount="20.00", payer="ben~x.com", sharers=all3()),
    );
    assert sum([b.balance_cents for b in view.balances]) == 0;
    assert len(view.settle) == 2;
    for s in view.settle {
        view = record_payment(reg, "cy~x.com", tid, s.from_user, s.to_user, s.amount);
        assert sum([b.balance_cents for b in view.balances]) == 0;
    }
    assert all([b.balance_cents == 0 for b in view.balances]);
    assert view.settle == [];
    assert len(view.payments) == 2;
    assert view.payments[0].created >= view.payments[1].created;
    rows = {b.user: b for b in view.balances};
    assert rows["cy~x.com"].paid == "39.99" and rows["cy~x.com"].owes == "39.99";
    assert rows["ana~x.com"].paid == "100.00" and rows["ana~x.com"].owes == "100.00";
}

test "a payment is between two members, and more than nothing" {
    reg = fresh();
    tid = trio(reg);
    assert "two members"
        in refused(
            lambda { record_payment(reg, "ana~x.com", tid, "ana~x.com", "eve~x.com", "5"); }
        );
    assert "one member to another"
        in refused(
            lambda { record_payment(reg, "ana~x.com", tid, "ana~x.com", "ana~x.com", "5"); }
        );
    assert "more than 0.00"
        in refused(
            lambda { record_payment(reg, "ana~x.com", tid, "ana~x.com", "ben~x.com", "0.00"); }
        );
    assert "amount"
        in refused(
            lambda { record_payment(reg, "ana~x.com", tid, "ana~x.com", "ben~x.com", "five"); }
        );
}

test "a deleted payment no longer counts" {
    reg = fresh();
    tid = trio(reg);
    view = record_payment(reg, "ana~x.com", tid, "ana~x.com", "ben~x.com", "7.25");
    rows = {b.user: b.balance for b in view.balances};
    assert rows == {"ana~x.com": "7.25", "ben~x.com": "-7.25", "cy~x.com": "0.00"};
    view = delete_payment(reg, "cy~x.com", view.payments[0].id);
    assert view.payments == [];
    assert all([b.balance_cents == 0 for b in view.balances]);
}

test "a person cannot record or delete payments in a trip they are not a member of" {
    reg = fresh();
    tid = trio(reg);
    view = record_payment(reg, "ana~x.com", tid, "ana~x.com", "ben~x.com", "5");
    pid = view.payments[0].id;
    assert "not a member"
        in refused(
            lambda { record_payment(reg, "eve~x.com", tid, "ana~x.com", "ben~x.com", "5"); }
        );
    assert "not a member" in refused(lambda { delete_payment(reg, "eve~x.com", pid); });
    assert "not a member" in refused(lambda { delete_payment(reg, "eve~x.com", tid); });
    assert len(trip_view(reg, "ana~x.com", tid).payments) == 1;
}

test "once settled, a member leaves, and what involved them can no longer change" {
    reg = fresh();
    tid = trio(reg);
    view = add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Taxi", amount="9", payer="ana~x.com", sharers=all3()),
    );
    eid = view.expenses[0].id;
    view = record_payment(reg, "ben~x.com", tid, "ben~x.com", "ana~x.com", "3");
    pid = view.payments[0].id;
    leave_trip(reg, "ben~x.com", tid);
    view = trip_view(reg, "ana~x.com", tid);
    assert [b.user for b in view.balances] == ["ana~x.com", "cy~x.com"];
    assert sum([b.balance_cents for b in view.balances]) == 0;
    assert [(s.from_user, s.to_user, s.amount) for s in view.settle] == [
        ("cy~x.com", "ana~x.com", "3.00"),
    ];
    redo = ExpenseDraft(
        what="Taxi", amount="9", payer="ana~x.com", sharers=["ana~x.com", "cy~x.com"]
    );
    assert "ben has left" in refused(lambda { edit_expense(reg, "ana~x.com", eid, redo); });
    assert "ben has left" in refused(lambda { delete_expense(reg, "ana~x.com", eid); });
    assert "ben has left" in refused(lambda { delete_payment(reg, "ana~x.com", pid); });
}

test "once a day, each member who owes more than 20.00 is reminded, until they dismiss it" {
    reg = fresh();
    tid = trio(reg);
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Hotel", amount="102.30", payer="ana~x.com", sharers=all3()),
    );
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(
            what="Snacks", amount="60.00", payer="ben~x.com", sharers=["ben~x.com", "cy~x.com"]
        ),
    );
    assert send_reminders(reg, "2027-05-01") == 1;
    assert reminders_of(reg, "ben~x.com") == [];
    assert reminders_of(reg, "ana~x.com") == [];
    notes = reminders_of(reg, "cy~x.com");
    assert [n.text for n in notes] == ["You owe 64.10 in Lisbon 2027"];
    assert notes[0].trip_id == tid and notes[0].currency == "EUR";
    assert send_reminders(reg, "2027-05-01") == 0;
    assert len(reminders_of(reg, "cy~x.com")) == 1;
    assert send_reminders(reg, "2027-05-02") == 1;
    assert [n.text for n in reminders_of(reg, "cy~x.com")] == ["You owe 64.10 in Lisbon 2027"];
    assert [n.day for n in reminders_of(reg, "cy~x.com")] == ["2027-05-02"];
    left = dismiss_reminder(reg, "cy~x.com", reminders_of(reg, "cy~x.com")[0].id);
    assert left == [];
    assert reminders_of(reg, "cy~x.com") == [];
}

test "owing exactly 20.00 brings no reminder" {
    reg = fresh();
    t = create_trip(reg, "ana~x.com", "Oslo", "NOK");
    join_trip(reg, "ben~x.com", t.code);
    add_expense(
        reg,
        "ana~x.com",
        t.id,
        ExpenseDraft(
            what="Fuel", amount="40.00", payer="ana~x.com", sharers=["ana~x.com", "ben~x.com"]
        ),
    );
    assert send_reminders(reg, "2027-05-01") == 0;
    add_expense(
        reg,
        "ana~x.com",
        t.id,
        ExpenseDraft(
            what="Gum", amount="0.02", payer="ana~x.com", sharers=["ana~x.com", "ben~x.com"]
        ),
    );
    assert send_reminders(reg, "2027-05-01") == 1;
    assert [n.text for n in reminders_of(reg, "ben~x.com")] == ["You owe 20.01 in Oslo"];
}

test "a person cannot dismiss someone else's reminder" {
    reg = fresh();
    tid = trio(reg);
    add_expense(
        reg,
        "ana~x.com",
        tid,
        ExpenseDraft(what="Hotel", amount="300", payer="ana~x.com", sharers=all3()),
    );
    send_reminders(reg, "2027-05-01");
    note = reminders_of(reg, "ben~x.com")[0];
    assert "not yours" in refused(lambda { dismiss_reminder(reg, "cy~x.com", note.id); });
    assert "not yours" in refused(lambda { dismiss_reminder(reg, "eve~x.com", note.id); });
    assert "not yours" in refused(lambda { dismiss_reminder(reg, "ben~x.com", tid); });
    assert len(reminders_of(reg, "ben~x.com")) == 1;
}
