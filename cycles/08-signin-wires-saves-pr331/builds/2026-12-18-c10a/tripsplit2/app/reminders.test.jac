obj Crew {
    has trip: Trip,
        ana: Person,
        ben: Person,
        cy: Person;
}

def crew -> Crew {
    ana = person_of("ana");
    ana.name = "Ana";
    ben = person_of("ben");
    ben.name = "Ben";
    cy = person_of("cy");
    cy.name = "Cy";
    t = new_trip(ana, "Lisbon 2027", "EUR");
    join_by_code(ben, t.code);
    join_by_code(cy, t.code);
    return Crew(trip=t, ana=ana, ben=ben, cy=cy);
}

def spend(c: Crew, amount: str, payer: Person, sharers: list[Person]) {
    add_expense(
        payer,
        c.trip,
        ExpenseDraft(
            what="Something",
            amount=amount,
            payer=jid(payer),
            sharers=[jid(m) for m in sharers],
            exact=False,
            amounts=[],
        ),
    );
}

def texts(p: Person) -> list[str] {
    return [notice_of(r).text for r in reminders_of(p)];
}

test "a member who owes more than 20.00 is reminded of what they owe" {
    c = crew();
    spend(c, "68.20", c.ana, [c.ana, c.ben]);
    assert remind_all("2027-03-01") == 1;
    assert texts(c.ben) == ["You owe 34.10 in Lisbon 2027"];
    assert texts(c.ana) == [];
    assert texts(c.cy) == [];
}

test "owing 20.00 exactly is no reason for a reminder" {
    c = crew();
    spend(c, "40.00", c.ana, [c.ana, c.ben]);
    spend(c, "20.02", c.ana, [c.ana, c.cy]);
    remind_all("2027-03-01");
    assert texts(c.ben) == [];
    assert texts(c.cy) == [];
}

test "a reminder not yet dismissed is brought up to date, not repeated" {
    c = crew();
    spend(c, "68.20", c.ana, [c.ana, c.ben]);
    remind_all("2027-03-01");
    spend(c, "10.00", c.ana, [c.ben]);
    remind_all("2027-03-02");
    assert texts(c.ben) == ["You owe 44.10 in Lisbon 2027"];
    assert [r.day for r in reminders_of(c.ben)] == ["2027-03-02"];
}

test "a dismissed reminder is gone until the next day's reminders" {
    c = crew();
    spend(c, "68.20", c.ana, [c.ana, c.ben]);
    remind_all("2027-03-01");
    dismiss(c.ben, jid(reminders_of(c.ben)[0]));
    assert texts(c.ben) == [];
    remind_all("2027-03-02");
    assert texts(c.ben) == ["You owe 34.10 in Lisbon 2027"];
}

test "a person can't dismiss someone else's reminder" {
    c = crew();
    spend(c, "68.20", c.ana, [c.ana, c.ben]);
    remind_all("2027-03-01");
    try {
        dismiss(c.ana, jid(reminders_of(c.ben)[0]));
        assert False, "dismissed another person's reminder";
    } except RemoteRejected {}
    assert len(reminders_of(c.ben)) == 1;
}

test "the daily run reminds once a day, however often it is called" {
    c = crew();
    spend(c, "68.20", c.ana, [c.ana, c.ben]);
    daily_reminders();
    dismiss(c.ben, jid(reminders_of(c.ben)[0]));
    daily_reminders();
    assert texts(c.ben) == [];
    assert [d.day for d in [root.shared --> [?:Daily]]] == [today()];
}
