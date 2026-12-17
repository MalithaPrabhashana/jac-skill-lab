"""The graph kinds of thing: people, trips with invite codes, expenses, payments and reminders, and the write lock."""

import from threading { Lock }

glob guard: Lock = Lock();

node Account {
    has username: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str;
}

node Expense {
    has what: str,
        cents: int,
        payer: str,
        share_users: list[str],
        share_cents: list[int],
        exact: bool,
        stamp: int;
}

node Payment {
    has payer: str,
        payee: str,
        cents: int,
        stamp: int;
}

node Reminder {
    has trip_id: str,
        cents: int,
        text: str,
        stamp: int;
}

edge Member: Trip --> Account {}

edge Holds: Trip --> Expense {}

edge Recorded: Trip --> Payment {}

edge Notice: Account --> Reminder {}
