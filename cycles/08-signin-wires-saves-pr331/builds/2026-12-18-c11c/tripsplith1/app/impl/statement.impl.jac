impl accounts_of(who: str, trip_id: str) -> TripAccounts {
    trip = trip_of(who, trip_id);
    rows = accounts(charges_of(trip), members_of(trip));
    bal: dict[str, int] = {r.user: r.balance for r in rows};
    steps = settle(bal);
    return TripAccounts(
        lines=[
            AccountLine(
                user=r.user,
                paid=show_cents(r.paid),
                owed=show_cents(r.owed),
                balance=show_cents(r.balance),
            )
            for r in rows
        ],
        settle=[
            SettleLine(payer=s.payer, payee=s.payee, amount=show_cents(s.cents))
            for s in steps
        ],
    );
}
