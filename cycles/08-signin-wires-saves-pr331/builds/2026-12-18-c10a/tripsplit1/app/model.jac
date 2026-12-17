"""What the server sends a page: trips, members and their sums, as plain values in cents."""

obj TripSummary {
    has id: str,
        name: str,
        currency: str,
        members: int,
        balance: int = 0;
}

obj MemberView {
    has id: str,
        email: str,
        paid: int = 0,
        share: int = 0,
        balance: int = 0,
        me: bool = False;
}

obj ShareView {
    has person: str,
        email: str,
        cents: int;
}

obj ExpenseView {
    has id: str,
        what: str,
        cents: int,
        payer: str,
        payer_email: str,
        split: str,
        made: float,
        shares: list[ShareView] = [];
}

obj PaymentView {
    has id: str,
        from_id: str,
        from_email: str,
        to_id: str,
        to_email: str,
        cents: int,
        made: float;
}

obj Transfer {
    has from_id: str,
        from_email: str,
        to_id: str,
        to_email: str,
        cents: int;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        me: str,
        members: list[MemberView] = [],
        expenses: list[ExpenseView] = [],
        payments: list[PaymentView] = [],
        settle: list[Transfer] = [];
}

obj ReminderView {
    has id: str,
        text: str,
        trip: str;
}

obj Home {
    has email: str,
        trips: list[TripSummary] = [],
        reminders: list[ReminderView] = [];
}
