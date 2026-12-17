"""What the server and the pages pass each other: profiles, trips, expenses, balances, payments and reminders."""

obj Profile {
    has user: str,
        name: str,
        email: str;
}

obj TripCard {
    has id: str,
        name: str,
        currency: str,
        members: int,
        balance: int;
}

obj MemberLine {
    has id: str,
        name: str,
        me: bool;
}

obj ShareLine {
    has person: str,
        name: str,
        cents: int;
}

obj ExpenseLine {
    has id: str,
        what: str,
        cents: int,
        payer: str,
        payer_name: str,
        made: float,
        exact: bool,
        shares: list[ShareLine];
}

obj ExpenseDraft {
    has what: str,
        amount: str,
        payer: str,
        sharers: list[str],
        exact: bool,
        amounts: list[str];
}

obj BalanceLine {
    has id: str,
        name: str,
        me: bool,
        member: bool,
        paid: int,
        share: int,
        sent: int,
        received: int,
        balance: int;
}

obj Transfer {
    has from_id: str,
        from_name: str,
        to_id: str,
        to_name: str,
        cents: int;
}

obj PaymentLine {
    has id: str,
        from_id: str,
        from_name: str,
        to_id: str,
        to_name: str,
        cents: int,
        made: float;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        members: list[MemberLine],
        expenses: list[ExpenseLine],
        balances: list[BalanceLine],
        settle: list[Transfer],
        payments: list[PaymentLine];
}

obj Notice {
    has id: str,
        trip: str,
        text: str,
        day: str;
}
