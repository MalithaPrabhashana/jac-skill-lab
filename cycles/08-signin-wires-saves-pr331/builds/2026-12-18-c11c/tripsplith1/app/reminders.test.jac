import from stdjac { RemoteRejected }

def refused_dismiss(who: str, id: str) -> bool {
    try {
        mark_dismissed(who, id);
    } except RemoteRejected {
        return True;
    }
    return False;
}

test "a member who owes more than 20.00 is told, and one who owes exactly 20.00 is not" {
    rows = [
        Account(user="ana", paid=0, owed=2001, balance=-2001),
        Account(user="ben", paid=0, owed=2000, balance=-2000),
        Account(user="cy", paid=2000, owed=0, balance=2000),
    ];
    assert owed_reminders("Lisbon 2027", rows) == {"ana": "You owe 20.01 in Lisbon 2027"};
}

test "the reminder states the amount owed in the trip, as the app writes it" {
    rows = [Account(user="dee", paid=0, owed=3410, balance=-3410)];
    assert owed_reminders("Lisbon 2027", rows) == {"dee": "You owe 34.10 in Lisbon 2027"};
}

test "the daily reminder reaches the debtor once a day, until they dismiss it" {
    t = create_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    record_expense(
        "ben",
        jid(t),
        "Hotel",
        "50.00",
        "ben",
        "equal",
        [ShareLine(user="ana", included=True), ShareLine(user="ben", included=True)],
    );
    daily_reminders();
    daily_reminders();
    mine = reminders_of("ana");
    assert len(mine) == 1;
    assert mine[0].text == "You owe 25.00 in Lisbon 2027";
    assert len(reminders_of("ben")) == 0;
    assert refused_dismiss("ben", mine[0].id);
    mark_dismissed("ana", mine[0].id);
    assert len(reminders_of("ana")) == 0;
}

test "no reminder is made for a balance of 20.00 or less" {
    t = create_trip("ana", "Porto", "EUR");
    join_by_code("ben", t.code);
    record_expense(
        "ben",
        jid(t),
        "Coffee",
        "40.00",
        "ben",
        "equal",
        [ShareLine(user="ana", included=True), ShareLine(user="ben", included=True)],
    );
    daily_reminders();
    assert len(reminders_of("ana")) == 0;
}
