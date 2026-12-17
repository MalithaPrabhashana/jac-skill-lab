"""What the server sends the pages: a person's home, a trip with its members, entries, balances and settle-up list."""

obj TripCard {
    has id: str,
        name: str,
        currency: str,
        members: int,
        balance: str,
        balance_cents: int;
}

obj ReminderView {
    has id: str,
        text: str,
        trip_id: str;
}

obj HomeView {
    has email: str,
        trips: list[TripCard],
        reminders: list[ReminderView];
}

obj MemberView {
    has id: str,
        name: str,
        email: str,
        is_me: bool,
        paid: str,
        share: str,
        sent: str,
        received: str,
        balance: str,
        balance_cents: int;
}

obj ShareView {
    has person_id: str,
        name: str,
        amount: str;
}

obj EntryView {
    has id: str,
        kind: str,
        what: str,
        amount: str,
        day: str,
        payer_id: str,
        payer_name: str,
        exact: bool,
        shares: list[ShareView];
}

obj TransferView {
    has from_id: str,
        from_name: str,
        to_id: str,
        to_name: str,
        amount: str;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        me_id: str,
        members: list[MemberView],
        entries: list[EntryView],
        settle: list[TransferView];
}
