"""The shapes the server sends the pages: the same type on both sides of each call."""

obj TripRow {
    has id: str,
        name: str,
        currency: str,
        members: int;
}

obj MemberRow {
    has username: str;
}

obj ShareRow {
    has username: str,
        cents: int;
}

obj ExpenseRow {
    has id: str,
        what: str,
        cents: int,
        payer: str,
        kind: str,
        at: float,
        shares: list[ShareRow];
}

obj Transfer {
    has payer: str,
        payee: str,
        cents: int;
}

obj NoticeRow {
    has id: str,
        text: str,
        trip_id: str;
}

obj BalanceRow {
    has username: str,
        paid: int,
        owed: int,
        balance: int;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        me: str,
        members: list[MemberRow],
        expenses: list[ExpenseRow],
        balances: list[BalanceRow],
        settle: list[Transfer],
        can_leave: bool;
}
