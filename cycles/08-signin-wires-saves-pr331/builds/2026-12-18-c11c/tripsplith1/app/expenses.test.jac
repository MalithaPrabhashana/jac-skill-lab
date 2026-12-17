import from stdjac { RemoteRejected }

def refused_add(who: str, trip_id: str) -> bool {
    try {
        record_expense(
            who, trip_id, "Taxi", "5", who, "equal", [ShareLine(user=who, included=True)]
        );
    } except RemoteRejected {
        return True;
    }
    return False;
}

def refused_edit(who: str, id: str) -> bool {
    try {
        revise_expense(who, id, "Taxi", "9", who, "equal", [ShareLine(user=who, included=True)]);
    } except RemoteRejected {
        return True;
    }
    return False;
}

def refused_delete(who: str, id: str) -> bool {
    try {
        remove_expense(who, id);
    } except RemoteRejected {
        return True;
    }
    return False;
}

test "a member adds an equal expense, and the trip lists it with each share" {
    t = create_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    record_expense(
        "ana",
        jid(t),
        "Dinner",
        "30",
        "ana",
        "equal",
        [ShareLine(user="ana", included=True), ShareLine(user="ben", included=True)],
    );
    listed = expenses_of("ben", jid(t));
    assert len(listed) == 1;
    assert listed[0].title == "Dinner";
    assert listed[0].amount == "30.00";
    assert [s.amount for s in listed[0].shares] == ["15.00", "15.00"];
}

test "the expenses of a trip are listed newest first" {
    t = create_trip("ana", "Oslo", "NOK");
    record_expense(
        "ana", jid(t), "Bread", "4", "ana", "equal", [ShareLine(user="ana", included=True)]
    );
    record_expense(
        "ana", jid(t), "Wine", "9", "ana", "equal", [ShareLine(user="ana", included=True)]
    );
    assert [e.title for e in expenses_of("ana", jid(t))] == ["Wine", "Bread"];
}

test "a person outside a trip cannot add, edit or delete its expenses" {
    t = create_trip("ana", "Rome", "EUR");
    assert refused_add("cy", jid(t));
    id = record_expense(
        "ana", jid(t), "Taxi", "5", "ana", "equal", [ShareLine(user="ana", included=True)]
    );
    assert refused_edit("cy", id);
    assert refused_delete("cy", id);
    listed = expenses_of("ana", jid(t));
    assert len(listed) == 1;
    assert listed[0].amount == "5.00";
}

test "any member can edit or delete an expense, not only the one who added it" {
    t = create_trip("ana", "Oslo", "NOK");
    join_by_code("ben", t.code);
    id = record_expense(
        "ana",
        jid(t),
        "Dinner",
        "10",
        "ana",
        "equal",
        [ShareLine(user="ana", included=True), ShareLine(user="ben", included=True)],
    );
    revise_expense(
        "ben",
        id,
        "Lunch",
        "12",
        "ben",
        "exact",
        [
            ShareLine(user="ana", included=True, amount="10.00"),
            ShareLine(user="ben", included=True, amount="2.00"),
        ],
    );
    listed = expenses_of("ana", jid(t))[0];
    assert listed.title == "Lunch";
    assert listed.amount == "12.00";
    assert listed.payer == "ben";
    remove_expense("ben", id);
    assert len(expenses_of("ana", jid(t))) == 0;
}

test "an exact expense whose shares miss the amount is refused and not kept" {
    t = create_trip("ana", "Riga", "EUR");
    refused = False;
    try {
        record_expense(
            "ana",
            jid(t),
            "Tram",
            "5",
            "ana",
            "exact",
            [ShareLine(user="ana", included=True, amount="4.00")],
        );
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
    assert len(expenses_of("ana", jid(t))) == 0;
}

test "a trip's balances follow its expenses" {
    t = create_trip("ana", "Porto", "EUR");
    join_by_code("ben", t.code);
    record_expense(
        "ana",
        jid(t),
        "Dinner",
        "30",
        "ana",
        "equal",
        [ShareLine(user="ana", included=True), ShareLine(user="ben", included=True)],
    );
    assert balances(charges_of(t), members_of(t)) == {"ana": 1500, "ben": -1500};
}
