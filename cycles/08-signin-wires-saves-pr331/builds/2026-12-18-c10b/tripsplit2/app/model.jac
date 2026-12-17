"""What the server and the pages both read: the signed-in person, trips, expenses, balances and reminders."""

obj Me {
    has user: str,
        email: str,
        name: str;
}

obj MemberView {
    has user: str,
        email: str,
        name: str;
}

obj TripSummary {
    has id: str,
        name: str,
        currency: str,
        code: str,
        member_count: int,
        my_balance: str,
        my_balance_cents: int;
}

obj ShareView {
    has user: str,
        name: str,
        amount: str,
        cents: int;
}

obj ExpenseView {
    has id: str,
        what: str,
        amount: str,
        cents: int,
        payer: str,
        payer_name: str,
        exact: bool,
        created: float,
        shares: list[ShareView];
}

obj ExpenseDraft {
    has what: str,
        amount: str,
        payer: str,
        sharers: list[str],
        exact: bool = False,
        amounts: dict[str, str] = {};
}

obj PaymentView {
    has id: str,
        from_user: str,
        from_name: str,
        to_user: str,
        to_name: str,
        amount: str,
        cents: int,
        created: float;
}

obj BalanceView {
    has user: str,
        name: str,
        paid: str,
        owes: str,
        balance: str,
        balance_cents: int;
}

obj Transfer {
    has from_user: str,
        from_name: str,
        to_user: str,
        to_name: str,
        amount: str,
        cents: int;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        me: str,
        members: list[MemberView],
        expenses: list[ExpenseView] = [],
        payments: list[PaymentView] = [],
        balances: list[BalanceView] = [],
        settle: list[Transfer] = [];
}

obj ReminderView {
    has id: str,
        text: str,
        day: str,
        trip_id: str,
        currency: str;
}
