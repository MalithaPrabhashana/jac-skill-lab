"""The endpoints the pages call: who is signed in, their trips, one trip's page, its expenses, its balances and payments."""

import from stdjac { caller, RemoteRejected }

obj TripCard {
    has id: str,
        name: str,
        currency: str;
}

obj MemberRow {
    has user: str,
        name: str;
}

obj TripView {
    has id: str,
        name: str,
        currency: str,
        code: str,
        members: list[MemberRow];
}

obj ShareRow {
    has user: str,
        name: str,
        cents: int;
}

obj ExpenseRow {
    has id: str,
        kind: str,
        what: str,
        cents: int,
        payer: str,
        payer_name: str,
        shares: list[ShareRow],
        when: int;
}

obj BalanceRow {
    has user: str,
        name: str,
        paid: int,
        owed: int,
        payments: int,
        balance: int;
}

obj PaymentRow {
    has payer: str,
        payer_name: str,
        payee: str,
        payee_name: str,
        cents: int;
}

def:prot me -> str;

def:prot set_email(email: str) -> str;

def:prot my_trips -> list[TripCard];

def:prot create_trip(name: str, currency: str) -> TripCard;

def:prot join_trip(code: str) -> TripCard;

def:prot trip_view(trip_id: str) -> TripView;

def:prot leave_trip(trip_id: str);

def expense_row(t: Trip, e: Expense) -> ExpenseRow;

def:prot expenses_of_trip(trip_id: str) -> list[ExpenseRow];

def:prot save_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    sharers: list[str],
    exact: dict[str, str],
) -> ExpenseRow;

def:prot delete_expense(trip_id: str, expense_id: str);

def:prot balances_of_trip(trip_id: str) -> list[BalanceRow];

def:prot settle_up(trip_id: str) -> list[PaymentRow];

def:prot record_payment(trip_id: str, payer: str, payee: str, amount: str) -> ExpenseRow;

obj ReminderRow {
    has id: str,
        text: str,
        trip_id: str;
}

def:prot my_reminders -> list[ReminderRow];

def:prot dismiss_reminder(trip_id: str);
