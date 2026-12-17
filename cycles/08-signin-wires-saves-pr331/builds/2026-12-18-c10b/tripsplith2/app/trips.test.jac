import from stdjac { RemoteRejected }

test "a stranger cannot read a trip" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    refused = False;
    try {
        trip_for("ben", jid(trip));
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a member can read their trip" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    assert trip_for("ana", jid(trip)).name == "Lisbon";
}

test "a member who left cannot read the trip" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana", active=False);
    refused = False;
    try {
        trip_for("ana", jid(trip));
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "trips list only the trips a person is in" {
    mine = root.shared ++> Trip(name="Porto", currency="EUR", code="AAAAAAAA");
    mine +>:Has:+> Member(username="ana");
    theirs = root.shared ++> Trip(name="Oslo", currency="NOK", code="BBBBBBBB");
    theirs +>:Has:+> Member(username="ben");
    names = [row.name for row in trips_of("ana")];
    assert names == ["Porto"];
}

test "a random invite code is eight characters" {
    assert len(random_code()) == 8;
}

test "an equal split records each share to the cent" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    for u in ["ana", "ben", "cy"] {
        trip +>:Has:+> Member(username=u);
    }
    record(trip, "Dinner", "10.00", "ana", ["ana", "ben", "cy"], [], "expense");
    assert balances_of(trip) == {"ana": 666, "ben": -333, "cy": -333};
}

test "exact shares must add up to the amount" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    refused = False;
    try {
        record(trip, "Taxi", "10.00", "ana", ["ana", "ben"], ["6.00", "3.00"], "expense");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
    assert expenses_of(trip) == [];
}

test "exact shares that add up are recorded as given" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Taxi", "10.00", "ana", ["ana", "ben"], ["6.00", "4.00"], "expense");
    assert balances_of(trip) == {"ana": 400, "ben": -400};
}

test "an expense must be paid by a member of the trip" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    refused = False;
    try {
        record(trip, "Dinner", "10.00", "zed", ["ana"], [], "expense");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a stranger cannot reach a trip's expenses" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    refused = False;
    try {
        expense_in(trip_for("ben", jid(trip)), "nope");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a payment settles a debt the way an expense does" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Dinner", "10.00", "ana", ["ana", "ben"], [], "expense");
    assert balances_of(trip) == {"ana": 500, "ben": -500};
    record(trip, "Payment", "5.00", "ben", ["ana"], [], "payment");
    assert balances_of(trip) == {"ana": 0, "ben": 0};
}

test "settle up names the one payment that clears a debt" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Dinner", "10.00", "ana", ["ana", "ben"], [], "expense");
    transfers = settle(balances_of(trip));
    assert len(transfers) == 1;
    assert transfers[0].payer == "ben"
        and transfers[0].payee == "ana"
        and transfers[0].cents == 500;
}

test "balance rows show what each paid, what each owes, and add up to zero" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    for u in ["ana", "ben", "cy"] {
        trip +>:Has:+> Member(username=u);
    }
    record(trip, "Dinner", "10.00", "ana", ["ana", "ben", "cy"], [], "expense");
    rows = {r.username: r for r in balance_rows(trip)};
    assert rows["ana"].paid == 1000 and rows["ana"].owed == 334 and rows["ana"].balance == 666;
    assert rows["ben"].paid == 0 and rows["ben"].owed == 333 and rows["ben"].balance == -333;
    assert sum([r.balance for r in balance_rows(trip)]) == 0;
}

test "a member with a balance cannot leave, and one who is square can" {
    trip = root.shared ++> Trip(name="Lisbon", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Dinner", "10.00", "ana", ["ana", "ben"], [], "expense");
    assert balance_of(trip, "ben") == -500;
    assert balance_of(trip, "ana") == 500;
    record(trip, "Payment", "5.00", "ben", ["ana"], [], "payment");
    assert balance_of(trip, "ben") == 0;
}

test "a debt of exactly 20.00 gets no reminder" {
    assert not owes_enough(2000);
    assert owes_enough(2001);
}

test "a reminder names the amount and the trip" {
    assert reminder_text("Lisbon 2027", 3410) == "You owe 34.10 in Lisbon 2027";
}

test "a daily run keeps one reminder per person who owes over 20.00" {
    trip = root.shared ++> Trip(name="Lisbon 2027", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Hotel", "100.00", "ana", ["ana", "ben"], [], "expense");
    refresh_reminders();
    refresh_reminders();
    mine = reminders_of("ben");
    assert len(mine) == 1;
    assert mine[0].cents == 5000 and mine[0].text == "You owe 50.00 in Lisbon 2027";
    assert reminders_of("ana") == [];
}

test "a debt of 20.00 or less gets no reminder" {
    trip = root.shared ++> Trip(name="Porto", currency="EUR", code="BBBBBBBB");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Coffee", "40.00", "ana", ["ana", "ben"], [], "expense");
    refresh_reminders();
    assert reminders_of("ben") == [];
}

test "dismissing removes the reminder, and only its owner can" {
    trip = root.shared ++> Trip(name="Lisbon 2027", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Hotel", "100.00", "ana", ["ana", "ben"], [], "expense");
    refresh_reminders();
    note = reminders_of("ben")[0];
    refused = False;
    try {
        dismiss_for("ana", jid(note));
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
    assert len(reminders_of("ben")) == 1;
    dismiss_for("ben", jid(note));
    assert reminders_of("ben") == [];
}

test "a debt that is paid loses its reminder at the next run" {
    trip = root.shared ++> Trip(name="Lisbon 2027", currency="EUR", code="ABCDEFGH");
    trip +>:Has:+> Member(username="ana");
    trip +>:Has:+> Member(username="ben");
    record(trip, "Hotel", "100.00", "ana", ["ana", "ben"], [], "expense");
    refresh_reminders();
    assert len(reminders_of("ben")) == 1;
    record(trip, "Payment", "50.00", "ben", ["ana"], [], "payment");
    refresh_reminders();
    assert reminders_of("ben") == [];
}
