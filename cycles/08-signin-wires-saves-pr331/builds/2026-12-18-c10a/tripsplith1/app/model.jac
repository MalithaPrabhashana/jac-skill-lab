"""The graph Tripsplit keeps: people, trips and members, expenses and payments, and the reminders people are sent."""

node Person {
    has name: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str;
}

node Expense {
    has what: str,
        cents: int,
        payment: bool = False,
        when: float = 0.0,
        equal: bool = True;
}

edge Is: Root --> Person {}

edge Listed: Root --> Trip {}

edge Member: Person --> Trip {
    has notified: str = "";
}

node Reminder {
    has text: str,
        trip_id: str,
        day: str;
}

edge Notice: Person --> Reminder {}

edge Holds: Trip --> Expense {}

edge PaidBy: Expense --> Person {}

edge Share: Expense --> Person {
    has cents: int = 0;
}
