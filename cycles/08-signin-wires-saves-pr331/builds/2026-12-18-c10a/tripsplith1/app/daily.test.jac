test "only members who owe more than 20.00 are told, and only once a day" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    cat = Person(name="Cat");
    trip = Trip(name="Lisbon 2027", currency="EUR", code="LIS00009");
    for p in [ana, ben, cat] {
        p +>:Member:+> trip;
    }
    put_expense(
        trip,
        None,
        Draft(
            what="Hotel", cents=6000, payer=ana, sharers=[ben, cat], parts=[3410, 2590], equal=False
        ),
    );
    assert balance_in(ben, trip) == -3410;
    assert remind_trip(trip, "2027-03-01") == 2;
    assert remind_trip(trip, "2027-03-01") == 0;
    assert [r.text for r in [ben ->:Notice:->]] == ["You owe 34.10 in Lisbon 2027"];
    assert [r.text for r in [cat ->:Notice:->]] == ["You owe 25.90 in Lisbon 2027"];
    assert [r.text for r in [ana ->:Notice:->]] == [];
    assert remind_trip(trip, "2027-03-02") == 2;
    assert len([r for r in [ben ->:Notice:->]]) == 2;
}

test "exactly 20.00 owed is not more than 20.00, so no reminder" {
    ana = Person(name="Ana");
    ben = Person(name="Ben");
    trip = Trip(name="Porto", currency="EUR", code="POR00009");
    ana +>:Member:+> trip;
    ben +>:Member:+> trip;
    put_expense(
        trip,
        None,
        Draft(
            what="Lunch", cents=4000, payer=ana, sharers=[ben, ana], parts=[2000, 2000], equal=False
        ),
    );
    assert balance_in(ben, trip) == -2000;
    assert remind_trip(trip, "2027-03-01") == 0;
    assert [r.text for r in [ben ->:Notice:->]] == [];
}
