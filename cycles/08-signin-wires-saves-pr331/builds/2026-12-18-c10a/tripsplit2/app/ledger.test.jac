import random;
import time;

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

def draft(
    what: str, amount: str, payer: Person, sharers: list[Person], amounts: list[str] = []
) -> ExpenseDraft {
    return ExpenseDraft(
        what=what,
        amount=amount,
        payer=jid(payer),
        sharers=[jid(m) for m in sharers],
        exact=len(amounts) > 0,
        amounts=amounts,
    );
}

def cents_by_name(e: Expense) -> dict[str, int] {
    return {m.name: c for (m, c) in shares_of(e)};
}

def refused(c: Crew, d: ExpenseDraft) -> bool {
    try {
        add_expense(c.ana, c.trip, d);
    } except RemoteRejected {
        return True;
    }
    return False;
}

test "three members sharing 10.00 owe 3.34, 3.33 and 3.33" {
    c = crew();
    e = add_expense(c.ana, c.trip, draft("Taxi", "10.00", c.ana, [c.cy, c.ben, c.ana]));
    assert cents_by_name(e) == {"Ana": 334, "Ben": 333, "Cy": 333};
    assert payer_of(e) == c.ana;
    assert e.cents == 1000;
}

test "an equal share among some members leaves the others out" {
    c = crew();
    e = add_expense(c.ben, c.trip, draft("Museum", "25", c.ben, [c.ben, c.cy]));
    assert cents_by_name(e) == {"Ben": 1250, "Cy": 1250};
}

test "exact shares are kept as given when they add up to the amount" {
    c = crew();
    e = add_expense(
        c.ana, c.trip, draft("Dinner", "60.00", c.cy, [c.ana, c.cy], ["45.50", "14.50"])
    );
    assert cents_by_name(e) == {"Ana": 4550, "Cy": 1450};
    assert e.exact;
}

test "exact shares that don't add up to the amount are refused" {
    c = crew();
    assert refused(c, draft("Dinner", "60.00", c.cy, [c.ana, c.cy], ["45.50", "14.49"]));
    assert expenses_of(c.trip) == [];
}

test "an expense needs a purpose, an amount above zero, a member who paid and members who share it" {
    c = crew();
    stranger = person_of("dee");
    assert refused(c, draft("  ", "10", c.ana, [c.ana]));
    assert refused(c, draft("Taxi", "0", c.ana, [c.ana]));
    assert refused(c, draft("Taxi", "ten", c.ana, [c.ana]));
    assert refused(c, draft("Taxi", "10.001", c.ana, [c.ana]));
    assert refused(c, draft("Taxi", "10", stranger, [c.ana]));
    assert refused(c, draft("Taxi", "10", c.ana, []));
    assert refused(c, draft("Taxi", "10", c.ana, [c.ana, stranger]));
    assert refused(c, draft("Taxi", "10", c.ana, [c.ana, c.ana]));
    assert expenses_of(c.trip) == [];
}

test "any member can edit an expense, and its shares are made again" {
    c = crew();
    e = add_expense(c.ana, c.trip, draft("Taxi", "10.00", c.ana, [c.ana, c.ben, c.cy]));
    change_expense(
        c.cy, c.trip, jid(e), draft("Taxi to the airport", "12.00", c.ben, [c.ana, c.ben])
    );
    assert e.what == "Taxi to the airport";
    assert payer_of(e) == c.ben;
    assert cents_by_name(e) == {"Ana": 600, "Ben": 600};
    assert len([e ->:PaidBy:->]) == 1;
}

test "any member can delete an expense" {
    c = crew();
    e = add_expense(c.ana, c.trip, draft("Taxi", "10.00", c.ana, [c.ana, c.ben]));
    drop_expense(c.ben, c.trip, jid(e));
    assert expenses_of(c.trip) == [];
}

test "an expense of another trip can't be reached through this one" {
    c = crew();
    other = new_trip(c.ana, "Porto", "EUR");
    e = add_expense(c.ana, other, draft("Taxi", "10.00", c.ana, [c.ana]));
    try {
        drop_expense(c.ana, c.trip, jid(e));
        assert False, "deleted another trip's expense";
    } except RemoteRejected {}
    assert expenses_of(other) == [e];
}

test "the trip lists its expenses newest first" {
    c = crew();
    for what in ["Flights", "Hotel", "Dinner"] {
        add_expense(c.ana, c.trip, draft(what, "10", c.ana, [c.ana]));
        time.sleep(0.01);
    }
    v = view_of(c.ben, c.trip);
    assert [x.what for x in v.expenses] == ["Dinner", "Hotel", "Flights"];
}

def balances_by_name(t: Trip) -> dict[str, int] {
    return {x.person.name: x.balance() for x in tallies(t)};
}

test "each member's balance is what they paid less what they owe" {
    c = crew();
    add_expense(c.ana, c.trip, draft("Hotel", "90.00", c.ana, [c.ana, c.ben, c.cy]));
    add_expense(c.ben, c.trip, draft("Taxi", "10.00", c.ben, [c.ana, c.ben, c.cy]));
    board = {x.person.name: x for x in tallies(c.trip)};
    assert (board["Ana"].paid, board["Ana"].share) == (9000, 3334);
    assert (board["Ben"].paid, board["Ben"].share) == (1000, 3333);
    assert (board["Cy"].paid, board["Cy"].share) == (0, 3333);
    assert balances_by_name(c.trip) == {"Ana": 5666, "Ben": -2333, "Cy": -3333};
}

test "balances always add up to zero" {
    c = crew();
    people = [c.ana, c.ben, c.cy];
    rng = random.Random(3);
    for n in range(30) {
        payer = rng.choice(people);
        sharers = [m for m in people if rng.random() < 0.7] or [payer];
        amount = f"{rng.randint(1, 20000) / 100:.2f}";
        add_expense(c.ana, c.trip, draft(f"Thing {n}", amount, payer, sharers));
        assert sum(balances_by_name(c.trip).values()) == 0;
    }
    add_payment(c.ben, c.trip, jid(c.ben), jid(c.ana), "12.34");
    assert sum(balances_by_name(c.trip).values()) == 0;
}

test "a payment changes the balances as an expense does" {
    c = crew();
    add_expense(c.ben, c.trip, draft("Tickets", "25.00", c.ben, [c.ana, c.ben]));
    assert balances_by_name(c.trip) == {"Ana": -1250, "Ben": 1250, "Cy": 0};
    assert [(t.from_name, t.to_name, t.cents) for t in settle_up(c.trip)] == [("Ana", "Ben", 1250)];
    add_payment(c.ana, c.trip, jid(c.ana), jid(c.ben), "12.50");
    assert balances_by_name(c.trip) == {"Ana": 0, "Ben": 0, "Cy": 0};
    assert settle_up(c.trip) == [];
}

test "recording every settle-up payment brings every balance to zero" {
    c = crew();
    add_expense(c.ana, c.trip, draft("Hotel", "300.00", c.ana, [c.ana, c.ben, c.cy]));
    add_expense(
        c.cy,
        c.trip,
        draft("Dinner", "75.10", c.cy, [c.ana, c.ben, c.cy], ["20.00", "40.00", "15.10"]),
    );
    add_expense(c.ben, c.trip, draft("Fuel", "33.33", c.ben, [c.ben, c.cy]));
    transfers = settle_up(c.trip);
    assert len(transfers) <= 2;
    for t in transfers {
        add_payment(c.ana, c.trip, t.from_id, t.to_id, show_cents(t.cents));
    }
    assert balances_by_name(c.trip) == {"Ana": 0, "Ben": 0, "Cy": 0};
}

test "a payment goes between two different members of the trip" {
    c = crew();
    stranger = person_of("dee");
    for (a, b, amount) in [
        (c.ana, c.ana, "5"),
        (c.ana, stranger, "5"),
        (c.ana, c.ben, "0"),
        (c.ana, c.ben, "-1"),
    ] {
        try {
            add_payment(c.ana, c.trip, jid(a), jid(b), amount);
            assert False, f"recorded a payment of {amount}";
        } except RemoteRejected {}
    }
    assert payments_of(c.trip) == [];
}

test "a deleted payment no longer counts" {
    c = crew();
    add_expense(c.ben, c.trip, draft("Tickets", "25.00", c.ben, [c.ana, c.ben]));
    pay = add_payment(c.ana, c.trip, jid(c.ana), jid(c.ben), "12.50");
    drop_payment(c.cy, c.trip, jid(pay));
    assert balances_by_name(c.trip)["Ana"] == -1250;
}

test "a member leaves a trip only when their balance in it is zero" {
    c = crew();
    add_expense(c.ben, c.trip, draft("Tickets", "25.00", c.ben, [c.ana, c.ben]));
    for p in [c.ana, c.ben] {
        try {
            leave(p, c.trip);
            assert False, f"{p.name} left owing or owed";
        } except RemoteRejected {}
        assert is_member(p, c.trip);
    }
    leave(c.cy, c.trip);
    assert not is_member(c.cy, c.trip);
    assert trips_of(c.cy) == [];
    add_payment(c.ana, c.trip, jid(c.ana), jid(c.ben), "12.50");
    leave(c.ana, c.trip);
    assert [m.name for m in members_of(c.trip)] == ["Ben"];
}

test "someone who left still shows when a change leaves them owing" {
    c = crew();
    e = add_expense(c.cy, c.trip, draft("Lunch", "20.00", c.cy, [c.cy, c.ana]));
    add_payment(c.ana, c.trip, jid(c.ana), jid(c.cy), "10.00");
    leave(c.cy, c.trip);
    assert "Cy" not in balances_by_name(c.trip);
    drop_expense(c.ana, c.trip, jid(e));
    board = {x.person.name: x for x in tallies(c.trip)};
    assert board["Cy"].balance() == -1000 and not board["Cy"].member;
    assert sum(balances_by_name(c.trip).values()) == 0;
    assert [(t.from_name, t.to_name, t.cents) for t in settle_up(c.trip)] == [("Cy", "Ana", 1000)];
}
