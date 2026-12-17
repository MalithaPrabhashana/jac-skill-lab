impl find_person(who: str) -> Person | None {
    found = [root.shared --> [?:Person, user == who]];
    return found[0] if found else None;
}

impl person_of(who: str) -> Person {
    found = find_person(who);
    if found is not None {
        return found;
    }
    return root.shared ++> Person(user=who);
}

impl is_member(who: str, trip: Trip) -> bool {
    return len([trip ->:Member:-> [?:Person, user == who]]) > 0;
}

impl members_of(trip: Trip) -> list[str] {
    return sorted([p.user for p in [trip ->:Member:->]]);
}

impl trip_of(who: str, id: str) -> Trip {
    found = jobj(id);
    if isinstance(found, Trip) and is_member(who, found) {
        return found;
    }
    raise RemoteRejected(detail="no such trip is yours");
}

impl trips_of(who: str) -> list[Trip] {
    found = find_person(who);
    if found is None {
        return [];
    }
    return [found <-:Member:<-];
}

impl new_code -> str {
    taken = True;
    candidate = "";
    while taken {
        candidate = "".join([random.choice(CODE_LETTERS) for i in range(8)]);
        taken = len([root.shared --> [?:Trip, code == candidate]]) > 0;
    }
    return candidate;
}

impl create_trip(who: str, name: str, currency: str) -> Trip {
    title = name.strip();
    money = currency.strip().upper();
    if title == "" {
        raise RemoteRejected(detail="a trip needs a name");
    }
    if len(title) > 60 {
        raise RemoteRejected(detail="a trip's name is 60 characters at most");
    }
    if len(money) != 3 or not money.isalpha() {
        raise RemoteRejected(detail="the currency is a three-letter code, such as EUR");
    }
    trip = root.shared ++> Trip(name=title, currency=money, code=new_code());
    trip +>:Member:+> person_of(who);
    return trip;
}

impl join_by_code(who: str, code: str) -> Trip {
    wanted = code.strip().upper();
    found = [root.shared --> [?:Trip, code == wanted]];
    if not found {
        raise RemoteRejected(detail="no trip has that invite code");
    }
    trip = found[0];
    if not is_member(who, trip) {
        trip +>:Member:+> person_of(who);
    }
    return trip;
}

impl card_of(trip: Trip) -> TripCard {
    return TripCard(id=jid(trip), name=trip.name, currency=trip.currency);
}

impl view_of(who: str, id: str) -> TripView {
    trip = trip_of(who, id);
    return TripView(
        id=jid(trip),
        name=trip.name,
        currency=trip.currency,
        code=trip.code,
        members=members_of(trip),
        me=who,
    );
}

impl quit_trip(who: str, id: str) {
    trip = trip_of(who, id);
    owed = balances(charges_of(trip), members_of(trip))[who];
    if owed != 0 {
        raise RemoteRejected(
            detail=f"you can leave once your balance is zero; it is {show_cents(owed)}"
        );
    }
    person = [trip ->:Member:-> [?:Person, user == who]][0];
    trip del ->:Member:-> person;
}
