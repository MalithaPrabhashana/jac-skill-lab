impl new_code -> str {
    while True {
        fresh = "".join([secrets.choice(CODE_LETTERS) for _ in range(8)]);
        if not [root.shared --> [?:Trip, code == fresh]] {
            return fresh;
        }
    }
}

impl plain_code(code: str) -> str {
    return "".join([c for c in code.upper() if c in CODE_LETTERS]);
}

impl shown_code(code: str) -> str {
    return code[:4] + "-" + code[4:];
}

impl new_trip(p: Person, name: str, currency: str) -> Trip {
    title = name.strip();
    if title == "" {
        raise RemoteRejected(detail="Give the trip a name.");
    }
    if len(title) > 60 {
        raise RemoteRejected(detail="A trip's name is at most 60 characters.");
    }
    if currency not in CURRENCIES {
        raise RemoteRejected(detail=f"Tripsplit doesn't know the currency '{currency}'.");
    }
    now = time.time();
    t = root.shared ++> Trip(name=title, currency=currency, code=new_code(), made=now);
    p +>:Member(joined=now):+> t;
    return t;
}

impl join_by_code(p: Person, code: str) -> Trip {
    wanted = plain_code(code);
    found = [root.shared --> [?:Trip, code == wanted]] if len(wanted) == 8 else [];
    if not found {
        raise RemoteRejected(detail="No trip has that invite code.");
    }
    t = found[0];
    if not is_member(p, t) {
        p +>:Member(joined=time.time()):+> t;
    }
    return t;
}

impl trips_of(p: Person) -> list[Trip] {
    return sorted([p ->:Member:->], key=lambda (t: Trip) -> float { -t.made });
}

impl members_of(t: Trip) -> list[Person] {
    pairs = [(e.joined, [e <--][0]) for e in [edge t <-:Member:<-]];
    return [
        pr[1]
        for pr in sorted(pairs, key=lambda (pr: tuple[float, Person]) -> float { pr[0] })
    ];
}

impl is_member(p: Person, t: Trip) -> bool {
    return t in [p ->:Member:->];
}

impl trip_for(p: Person, id: str) -> Trip {
    t = jobj(id);
    if not isinstance(t, Trip) or not is_member(p, t) {
        raise RemoteRejected(detail="That trip doesn't exist, or you aren't a member of it.");
    }
    return t;
}

impl currencies -> list[str] {
    return CURRENCIES;
}
