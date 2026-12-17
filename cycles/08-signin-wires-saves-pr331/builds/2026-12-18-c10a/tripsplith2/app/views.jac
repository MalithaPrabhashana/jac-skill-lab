"""What the pages are sent: an outcome, a trip in a list, an expense, a person's books, a payment, and a trip."""

obj Outcome {
    has ok: bool,
        message: str = "",
        id: str = "";
}

obj TripCard {
    has id: str,
        name: str,
        currency: str;
}

obj ExpenseRow {
    has id: str = "",
        what: str = "",
        amount: str = "",
        cents: int = 0,
        payer: str = "",
        shares: str = "",
        users: list[str] = [],
        amounts: list[str] = [],
        exact: bool = False,
        stamp: int = 0;
}

obj MemberRow {
    has user: str = "",
        paid: str = "",
        owes: str = "",
        payments: str = "",
        balance: str = "",
        cents: int = 0;
}

obj TransferRow {
    has payer: str = "",
        payee: str = "",
        amount: str = "",
        cents: int = 0;
}

obj PaymentRow {
    has id: str = "",
        payer: str = "",
        payee: str = "",
        amount: str = "",
        stamp: int = 0;
}

obj ReminderRow {
    has id: str = "",
        trip_id: str = "",
        text: str = "",
        cents: int = 0;
}

obj TripView {
    has ok: bool = False,
        message: str = "",
        id: str = "",
        name: str = "",
        currency: str = "",
        code: str = "",
        members: list[str] = [],
        expenses: list[ExpenseRow] = [],
        rows: list[MemberRow] = [],
        settle: list[TransferRow] = [],
        payments: list[PaymentRow] = [],
        mine: str = "",
        mine_cents: int = 0;
}
