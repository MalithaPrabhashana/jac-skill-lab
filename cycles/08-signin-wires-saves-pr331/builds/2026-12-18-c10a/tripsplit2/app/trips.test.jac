test "the creator of a trip is its first member" {
    ana = person_of("ana");
    t = new_trip(ana, "  Lisbon 2027 ", "EUR");
    assert t.name == "Lisbon 2027";
    assert [m.user for m in members_of(t)] == ["ana"];
    assert len(t.code) == 8;
}

test "an invite code joins whoever enters it, in any case and with or without its hyphen" {
    ana = person_of("ana");
    ben = person_of("ben");
    t = new_trip(ana, "Lisbon 2027", "EUR");
    shown = shown_code(t.code);
    assert join_by_code(ben, shown.lower()) == t;
    assert join_by_code(ben, t.code) == t;
    assert [m.user for m in members_of(t)] == ["ana", "ben"];
}

test "a wrong invite code joins nothing" {
    ben = person_of("ben");
    try {
        join_by_code(ben, "AAAA-AAAA");
        assert False, "joined with a code no trip has";
    } except RemoteRejected {}
    assert trips_of(ben) == [];
}

test "a person sees only the trips they are a member of" {
    ana = person_of("ana");
    ben = person_of("ben");
    cy = person_of("cy");
    lisbon = new_trip(ana, "Lisbon 2027", "EUR");
    porto = new_trip(ben, "Porto", "EUR");
    join_by_code(cy, lisbon.code);
    assert [t.name for t in trips_of(ana)] == ["Lisbon 2027"];
    assert [t.name for t in trips_of(ben)] == ["Porto"];
    assert [t.name for t in trips_of(cy)] == ["Lisbon 2027"];
    assert trip_for(ana, jid(lisbon)) == lisbon;
}

test "a person who is not a member cannot reach a trip by its id" {
    ana = person_of("ana");
    ben = person_of("ben");
    t = new_trip(ana, "Lisbon 2027", "EUR");
    try {
        trip_for(ben, jid(t));
        assert False, "a stranger reached the trip";
    } except RemoteRejected {}
    try {
        trip_for(ben, "not an id");
        assert False, "an id that names nothing reached a trip";
    } except RemoteRejected {}
}

test "a trip needs a name and a known currency" {
    ana = person_of("ana");
    for (name, currency) in [("   ", "EUR"), ("Lisbon", "XYZ")] {
        try {
            new_trip(ana, name, currency);
            assert False, f"made a trip named '{name}' in {currency}";
        } except RemoteRejected {}
    }
}
