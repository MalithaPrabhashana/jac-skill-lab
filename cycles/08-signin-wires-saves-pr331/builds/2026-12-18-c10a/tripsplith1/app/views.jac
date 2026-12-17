"""The shapes Tripsplit sends to its pages: profiles, trips, members, expenses, shares and settlements."""

obj Profile {
    has name: str;
}

obj TripRow {
    has id: str,
        name: str,
        currency: str,
        code: str,
        members: int;
}

obj MemberLine {
    has id: str,
        name: str,
        paid: str,
        owed: str,
        balance: str,
        status: str;
}

obj ShareLine {
    has id: str,
        name: str,
        cents: int,
        text: str;
}

obj ExpenseLine {
    has id: str,
        what: str,
        cents: int,
        text: str,
        payer_id: str,
        payer: str,
        when: str,
        equal: bool,
        payment: bool,
        shares: list[ShareLine];
}

obj Settlement {
    has payer_id: str,
        payer: str,
        payee_id: str,
        payee: str,
        cents: int,
        text: str;
}

obj NoticeLine {
    has id: str,
        text: str;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        mine: str,
        members: list[MemberLine],
        settle: list[Settlement],
        expenses: list[ExpenseLine];
}
