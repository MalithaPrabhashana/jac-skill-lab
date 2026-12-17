import from stdjac { RemoteRejected }

test "a person sees only the trips they are a member of" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    lisbon = Trip(name="Lisbon", currency="EUR", code="LIS00001");
    porto = Trip(name="Porto", currency="EUR", code="POR00001");
    ana +>:Member:+> lisbon;
    ben +>:Member:+> porto;
    names = [t.name for t in trips_of(ana)];
    assert names == ["Lisbon"];
    assert [t.name for t in trips_of(ben)] == ["Porto"];
}

test "someone who is not a member cannot open a trip, by its id" {
    ana = Person(name="Ana");
    cat = Person(name="Cat");
    lisbon = Trip(name="Lisbon", currency="EUR", code="LIS00002");
    ana +>:Member:+> lisbon;
    refused = False;
    try {
        trip_for(cat, jid(lisbon));
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "a non-member opened the trip";
    assert trip_for(ana, jid(lisbon)) is lisbon;
}

test "three people sharing 10.00 owe 3.34, 3.33 and 3.33, and the balances add up to zero" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    cat = Person(name="Cat");
    trip = Trip(name="Madrid", currency="EUR", code="MAD00001");
    for p in [ana, ben, cat] {
        p +>:Member:+> trip;
    }
    put_expense(
        trip,
        None,
        Draft(
            what="Dinner",
            cents=1000,
            payer=ana,
            sharers=[ana, ben, cat],
            parts=split_equal(1000, 3),
            equal=True,
        ),
    );
    assert owed_in(ana, trip) == 334;
    assert owed_in(ben, trip) == 333;
    assert owed_in(cat, trip) == 333;
    assert paid_in(ana, trip) == 1000;
    assert balance_in(ana, trip) == 666;
    assert balance_in(ben, trip) + balance_in(cat, trip) + balance_in(ana, trip) == 0;
}

test "an edit changes one expense and its shares, and a delete takes it out of the balances" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    trip = Trip(name="Rome", currency="EUR", code="ROM00001");
    ana +>:Member:+> trip;
    ben +>:Member:+> trip;
    made = put_expense(
        trip,
        None,
        Draft(
            what="Taxi", cents=2000, payer=ana, sharers=[ana, ben], parts=[1000, 1000], equal=True
        ),
    );
    assert len(expenses_of(trip)) == 1;
    put_expense(
        trip,
        made,
        Draft(what="Taxi home", cents=2000, payer=ben, sharers=[ana], parts=[2000], equal=False),
    );
    assert len(expenses_of(trip)) == 1;
    assert expenses_of(trip)[0].what == "Taxi home";
    assert balance_in(ben, trip) == 2000;
    assert balance_in(ana, trip) == -2000;
    drop_expense(made);
    assert expenses_of(trip) == [];
    assert balance_in(ana, trip) == 0 and balance_in(ben, trip) == 0;
}

test "an expense of another trip is not found in this one" {
    ana = Person(name="Ana");
    lisbon = Trip(name="Lisbon", currency="EUR", code="LIS00003");
    faro = Trip(name="Faro", currency="EUR", code="FAR00001");
    ana +>:Member:+> lisbon;
    ana +>:Member:+> faro;
    made = put_expense(
        lisbon,
        None,
        Draft(what="Bus", cents=300, payer=ana, sharers=[ana], parts=[300], equal=True),
    );
    refused = False;
    try {
        expense_for(faro, jid(made));
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "an expense of Lisbon was found in Faro";
}

test "recording the settle-up plan as payments brings every balance to zero" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    cat = Person(name="Cat");
    trip = Trip(name="Porto", currency="EUR", code="POR00002");
    for p in [ana, ben, cat] {
        p +>:Member:+> trip;
    }
    put_expense(
        trip,
        None,
        Draft(
            what="Dinner",
            cents=1000,
            payer=ana,
            sharers=[ana, ben, cat],
            parts=split_equal(1000, 3),
            equal=True,
        ),
    );
    put_expense(
        trip,
        None,
        Draft(
            what="Taxi", cents=3000, payer=ben, sharers=[ana, cat], parts=[1000, 2000], equal=False
        ),
    );
    people = [ana, ben, cat];
    balances = [balance_in(p, trip) for p in people];
    assert sum(balances) == 0;
    plan: list[Transfer] = settle_plan(balances);
    for t in plan {
        put_expense(
            trip,
            None,
            Draft(
                what="Payment",
                cents=t.cents,
                payer=people[t.payer],
                sharers=[people[t.payee]],
                parts=[t.cents],
                equal=False,
                payment=True,
            ),
        );
    }
    assert [balance_in(p, trip) for p in people] == [0, 0, 0];
    assert len(plan) == 2;
    assert [e.payment for e in expenses_of(trip)].count(True) == 2;
}
