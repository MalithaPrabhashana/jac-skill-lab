"""The server's endpoints. Each one is for a signed-in person only, and works on that person's trips alone."""

import from stdjac { caller }

def:prot me -> str;

def:prot my_trips -> list[TripCard];

def:prot start_trip(name: str, currency: str) -> str;

def:prot join_trip(code: str) -> str;

def:prot trip_detail(id: str) -> TripView;

def:prot leave_trip(id: str);

def:prot trip_expenses(id: str) -> list[ExpenseView];

def:prot add_expense(
    trip_id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
) -> str;

def:prot edit_expense(
    id: str, title: str, amount: str, payer: str, split: str, lines: list[ShareLine]
);

def:prot delete_expense(id: str);

def:prot trip_accounts(id: str) -> TripAccounts;

def:prot pay(trip_id: str, payer: str, payee: str, amount: str) -> str;

def:prot my_reminders -> list[ReminderView];

def:prot dismiss_reminder(id: str);
