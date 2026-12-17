impl card_of(p: Person, t: Trip) -> TripCard {
    return TripCard(
        id=jid(t),
        name=t.name,
        currency=t.currency,
        members=len(members_of(t)),
        balance=balance_of(t, p),
    );
}

impl my_trips -> list[TripCard] {
    p = me();
    return [card_of(p, t) for t in trips_of(p)];
}

impl create_trip(name: str, currency: str) -> TripCard {
    p = me();
    return card_of(p, new_trip(p, name, currency));
}

impl join_trip(code: str) -> TripCard {
    p = me();
    return card_of(p, join_by_code(p, code));
}
