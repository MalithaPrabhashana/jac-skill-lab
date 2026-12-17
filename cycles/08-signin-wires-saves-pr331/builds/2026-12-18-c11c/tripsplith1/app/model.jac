"""The records trips are kept in, and the views of them that the pages read.

No space holds this module: every program that uses it compiles it."""

node Person {
    has user: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str;
}

edge Member: Trip --> Person {}

node Expense {
    has title: str,
        cents: int,
        payer: str,
        split: str,
        kind: str,
        shares: dict[str, int],
        at: int = 0;
}

edge Holds: Trip --> Expense {}

obj TripCard {
    has id: str,
        name: str,
        currency: str;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        members: list[str],
        me: str;
}

obj ShareLine {
    has user: str,
        included: bool,
        amount: str = "";
}

obj ExpenseView {
    has id: str,
        title: str,
        amount: str,
        payer: str,
        split: str,
        kind: str,
        shares: list[ShareLine];
}

obj AccountLine {
    has user: str,
        paid: str,
        owed: str,
        balance: str;
}

obj SettleLine {
    has payer: str,
        payee: str,
        amount: str;
}

obj TripAccounts {
    has lines: list[AccountLine],
        settle: list[SettleLine];
}

node Reminder {
    has user: str,
        text: str,
        trip_id: str,
        day: str,
        dismissed: bool = False;
}

edge Got: Person --> Reminder {}

obj ReminderView {
    has id: str,
        text: str,
        day: str;
}
