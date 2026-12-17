import from stdjac { RemoteRejected }

def refused_view(who: str, id: str) -> bool {
    try {
        view_of(who, id);
    } except RemoteRejected {
        return True;
    }
    return False;
}

def refused_leave(who: str, id: str) -> bool {
    try {
        quit_trip(who, id);
    } except RemoteRejected {
        return True;
    }
    return False;
}

test "a new trip has its maker as its only member, and an invite code" {
    t = create_trip("ana", "Lisbon 2027", "eur");
    v = view_of("ana", jid(t));
    assert v.name == "Lisbon 2027";
    assert v.currency == "EUR";
    assert v.members == ["ana"];
    assert len(v.code) == 8;
}

test "a trip's name and currency are checked" {
    refused_name = False;
    try {
        create_trip("ana", "   ", "EUR");
    } except RemoteRejected {
        refused_name = True;
    }
    assert refused_name;
    refused_currency = False;
    try {
        create_trip("ana", "Oslo", "EURO");
    } except RemoteRejected {
        refused_currency = True;
    }
    assert refused_currency;
}

test "joining by the invite code makes a person a member, once" {
    t = create_trip("ana", "Oslo", "NOK");
    join_by_code("ben", t.code.lower());
    join_by_code("ben", t.code);
    assert members_of(t) == ["ana", "ben"];
}

test "an unknown invite code joins nothing" {
    refused_code = False;
    try {
        join_by_code("hal", "NOPE0000");
    } except RemoteRejected {
        refused_code = True;
    }
    assert refused_code;
}

test "each person sees only the trips they are in" {
    create_trip("dia", "Paris", "EUR");
    b = create_trip("eli", "Kyoto", "JPY");
    assert [t.name for t in trips_of("dia")] == ["Paris"];
    assert [t.name for t in trips_of("eli")] == ["Kyoto"];
    join_by_code("dia", b.code);
    assert sorted([t.name for t in trips_of("dia")]) == ["Kyoto", "Paris"];
}

test "a person outside a trip cannot see it or leave it" {
    t = create_trip("fay", "Rome", "EUR");
    assert refused_view("cy", jid(t));
    assert refused_leave("cy", jid(t));
    assert members_of(t) == ["fay"];
}

test "a member with a zero balance can leave, and then cannot see the trip" {
    t = create_trip("fay", "Porto", "EUR");
    join_by_code("gus", t.code);
    quit_trip("gus", jid(t));
    assert members_of(t) == ["fay"];
    assert refused_view("gus", jid(t));
}
