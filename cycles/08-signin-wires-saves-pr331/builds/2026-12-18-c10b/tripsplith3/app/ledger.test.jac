import from stdjac { RemoteRejected }

test "the creator is the first and only member" {
    t = new_trip("ana", "Lisbon", "EUR");
    assert is_member("ana", t);
    assert not is_member("ben", t);
    assert [display_name(p) for p in members_of(t)] == ["ana"];
}

test "a person sees only the trips they are a member of" {
    lisbon = new_trip("ana", "Lisbon", "EUR");
    porto = new_trip("ben", "Porto", "EUR");
    assert [t.name for t in trips_of("ana")] == ["Lisbon"];
    assert [t.name for t in trips_of("ben")] == ["Porto"];
    assert [t.name for t in trips_of("cy")] == [];
    assert is_member("ana", lisbon) and not is_member("ana", porto);
}

test "a trip that is not yours cannot be opened" {
    t = new_trip("ana", "Lisbon", "EUR");
    refused = False;
    try {
        trip_for("ben", jid(t));
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "ben opened ana's trip";
    assert jid(trip_for("ana", jid(t))) == jid(t);
}

test "a made-up id opens nothing" {
    refused = False;
    try {
        trip_for("ana", "0" * 32);
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "an invite code adds the joiner, once" {
    t = new_trip("ana", "Lisbon", "EUR");
    joined = join_by_code("ben", t.code.lower());
    assert jid(joined) == jid(t);
    join_by_code("ben", t.code);
    assert is_member("ben", t);
    assert len(members_of(t)) == 2;
}

test "an invite code is typed with or without spaces and hyphens" {
    t = new_trip("ana", "Lisbon", "EUR");
    typed = t.code[:4] + "-" + t.code[4:].lower();
    assert jid(join_by_code("ben", typed)) == jid(t);
    assert jid(join_by_code("cy", " " + t.code[:4] + " " + t.code[4:] + " ")) == jid(t);
}

test "an unknown invite code joins nothing" {
    refused = False;
    try {
        join_by_code("ben", "NOSUCHCD");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "invite codes are eight characters from an unambiguous set" {
    t = new_trip("ana", "Lisbon", "EUR");
    assert len(t.code) == 8;
    for ch in t.code {
        assert ch in "ABCDEFGHJKMNPQRSTUVWXYZ23456789";
    }
}

test "a member leaves a trip and no longer sees it" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    drop_membership("ben", t);
    assert not is_member("ben", t);
    assert is_member("ana", t);
}

test "an email belongs to one person" {
    claim_email("ana", "ana@example.com");
    assert claim_email("ana", "ana@example.com") == "ana@example.com";
    refused = False;
    try {
        claim_email("ben", "ana@example.com");
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "an equal split leaves the balances adding to zero, with the first sharer owing the extra cent" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    join_by_code("cy", t.code);
    add_expense(t, "dinner", 1000, "ana", {"ana": 334, "ben": 333, "cy": 333});
    assert balances_of(t) == {"ana": 666, "ben": -333, "cy": -333};
    assert sum(balances_of(t).values()) == 0;
}

test "balances add to zero across many expenses" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    join_by_code("cy", t.code);
    add_expense(t, "taxi", 2350, "ben", {"ana": 784, "ben": 783, "cy": 783});
    add_expense(t, "hotel", 30000, "ana", {"ana": 10000, "ben": 10000, "cy": 10000});
    add_expense(t, "tour", 1, "cy", {"ben": 1});
    bal = balances_of(t);
    assert sum(bal.values()) == 0;
    assert bal["ana"] == 30000 - 784 - 10000;
    assert bal["ben"] == 2350 - 783 - 10000 - 1;
    assert bal["cy"] == -783 - 10000 + 1;
}

test "a member who owes cannot leave until the balance is zero" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "dinner", 1000, "ana", {"ana": 500, "ben": 500});
    refused = False;
    try {
        drop_membership("ben", t);
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "ben left while owing";
    assert is_member("ben", t);
    add_expense(t, "ben pays back", 500, "ben", {"ana": 500});
    drop_membership("ben", t);
    assert not is_member("ben", t);
}

test "an expense is changed or removed only within its own trip" {
    mine = new_trip("ana", "Lisbon", "EUR");
    theirs = new_trip("ben", "Porto", "EUR");
    e = add_expense(theirs, "dinner", 1000, "ben", {"ben": 1000});
    refused = False;
    try {
        expense_of(mine, jid(e));
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "ana reached ben's expense";
    assert len(expenses_of(theirs)) == 1;
}

test "removing an expense takes it out of the balances" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    e = add_expense(t, "dinner", 1000, "ana", {"ana": 500, "ben": 500});
    assert balances_of(t) == {"ana": 500, "ben": -500};
    remove_expense(t, jid(e));
    assert balances_of(t) == {"ana": 0, "ben": 0};
    assert expenses_of(t) == [];
}

test "a payment moves the balances the way an expense does" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "dinner", 1000, "ana", {"ana": 500, "ben": 500});
    assert balances_of(t) == {"ana": 500, "ben": -500};
    add_payment(t, "ben", "ana", 500);
    assert balances_of(t) == {"ana": 0, "ben": 0};
    assert sum(balances_of(t).values()) == 0;
}

test "a breakdown keeps paid, share and payments apart" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    join_by_code("cy", t.code);
    add_expense(t, "dinner", 1000, "ana", {"ana": 334, "ben": 333, "cy": 333});
    add_payment(t, "ben", "ana", 200);
    parts = breakdown_of(t);
    assert parts["ana"] == [1000, 334, -200];
    assert parts["ben"] == [0, 333, 200];
    assert parts["cy"] == [0, 333, 0];
    for who in parts.keys() {
        assert parts[who][0] - parts[who][1] + parts[who][2] == balances_of(t)[who];
    }
}

test "a payment goes from one member of the trip to another, for more than zero" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    for (payer, payee, cents) in [
        ("ana", "ana", 100),
        ("ana", "ben", 0),
        ("ana", "cy", 100),
        ("cy", "ana", 100),
    ] {
        refused = False;
        try {
            add_payment(t, payer, payee, cents);
        } except RemoteRejected {
            refused = True;
        }
        assert refused, f"accepted {payer} to {payee} for {cents}";
    }
    assert expenses_of(t) == [];
}

test "a recorded payment can be taken back" {
    t = new_trip("ana", "Lisbon", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "dinner", 1000, "ana", {"ana": 500, "ben": 500});
    p = add_payment(t, "ben", "ana", 500);
    assert balances_of(t) == {"ana": 0, "ben": 0};
    remove_expense(t, jid(p));
    assert balances_of(t) == {"ana": 500, "ben": -500};
}

test "a debt of more than 20.00 is told, in the words the app uses" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 6820, "ana", {"ana": 3410, "ben": 3410});
    assert remind_everyone("2026-12-18") == 1;
    assert notes_of("ben") == [(jid(t), "You owe 34.10 in Lisbon 2027")];
    assert notes_of("ana") == [];
}

test "owing exactly 20.00 is not told" {
    t = new_trip("ana", "Porto", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "tickets", 4000, "ana", {"ana": 2000, "ben": 2000});
    remind_everyone("2026-12-18");
    assert notes_of("ben") == [];
}

test "a trip is told once a day, not again on the same day" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 4000, "ana", {"ana": 1000, "ben": 3000});
    assert remind_everyone("2026-12-18") == 1;
    dismiss("ben", t);
    assert remind_everyone("2026-12-18") == 0;
    assert notes_of("ben") == [];
}

test "the next day the note is refreshed with what is owed then" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 4000, "ana", {"ana": 1000, "ben": 3000});
    remind_everyone("2026-12-18");
    add_expense(t, "bus", 1000, "ana", {"ben": 1000});
    assert remind_everyone("2026-12-19") == 1;
    assert notes_of("ben") == [(jid(t), "You owe 40.00 in Lisbon 2027")];
}

test "a note goes once what is owed is paid, the next day" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 4000, "ana", {"ana": 1000, "ben": 3000});
    remind_everyone("2026-12-18");
    assert len(notes_of("ben")) == 1;
    add_payment(t, "ben", "ana", 3000);
    remind_everyone("2026-12-19");
    assert notes_of("ben") == [];
}

test "a person dismisses their own note, and cannot dismiss another's" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 4000, "ana", {"ana": 1000, "ben": 3000});
    remind_everyone("2026-12-18");
    refused = False;
    try {
        dismiss("ana", t);
    } except RemoteRejected {
        refused = True;
    }
    assert refused, "ana dismissed ben's note";
    assert len(notes_of("ben")) == 1;
    dismiss("ben", t);
    assert notes_of("ben") == [];
}

test "dismissing a note that is not there is refused" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    refused = False;
    try {
        dismiss("ana", t);
    } except RemoteRejected {
        refused = True;
    }
    assert refused;
}

test "a person who has left the trip is not told of it" {
    t = new_trip("ana", "Lisbon 2027", "EUR");
    join_by_code("ben", t.code);
    add_expense(t, "hotel", 4000, "ana", {"ana": 1000, "ben": 3000});
    remind_everyone("2026-12-18");
    add_payment(t, "ben", "ana", 3000);
    drop_membership("ben", t);
    remind_everyone("2026-12-19");
    assert notes_of("ben") == [];
}
