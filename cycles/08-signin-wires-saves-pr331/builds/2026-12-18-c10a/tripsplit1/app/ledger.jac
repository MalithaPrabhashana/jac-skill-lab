"""Trips and their members, kept as a graph under the shared root, and the rules of who may see and change each."""

import random;
import threading;
import time;
import from stdjac { RemoteRejected, jobj }

glob guard: threading.Lock = threading.Lock();

glob code_letters: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

glob remind_over: int = 2000;

node Person {
    has account: str,
        email: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str,
        made: float = 0.0,
        joins: int = 0,
        entries: int = 0;
}

node Expense {
    has what: str,
        cents: int,
        split: str = "equal",
        made: float = 0.0,
        seq: int = 0;
}

node Payment {
    has cents: int,
        made: float = 0.0,
        seq: int = 0;
}

node Reminder {
    has text: str,
        trip: str,
        day: str;
}

node Clock {
    has last_day: str = "";
}

edge Member: Trip --> Person {
    has seq: int = 0;
}

edge Spent: Trip --> Expense {}

edge PaidBy: Expense --> Person {}

edge ShareOf: Expense --> Person {
    has cents: int;
}

edge Settled: Trip --> Payment {}

edge Reminds: Person --> Reminder {}

edge PaidFrom: Payment --> Person {}

edge PaidTo: Payment --> Person {}

def person_for(user: str) -> Person;

def find_trip(user: str, trip_id: str) -> Trip;

def members_of(trip: Trip) -> list[Person];

def sums_of(trip: Trip) -> dict[str, tuple[int, int]];

def balance_of(trip: Trip, who: Person) -> int;

def find_payment(user: str, payment_id: str) -> Payment;

def record_payment(user: str, trip_id: str, from_id: str, to_id: str, amount: str) -> Payment;

def drop_payment(user: str, payment_id: str);

def payments_of(trip: Trip) -> list[PaymentView];

def settle_up(trip: Trip) -> list[Transfer];

def find_expense(user: str, expense_id: str) -> Expense;

def trip_of_expense(expense: Expense) -> Trip;

def member_by_id(trip: Trip, person_id: str) -> Person;

def shares_for(
    trip: Trip, amount: str, sharers: list[str], exact: list[str]
) -> list[tuple[Person, int]];

def fill_expense(expense: Expense, what: str, payer: Person, shares: list[tuple[Person, int]]);

def record_expense(
    user: str,
    trip_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharers: list[str],
    exact: list[str],
) -> Expense;

def change_expense(
    user: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharers: list[str],
    exact: list[str],
);

def drop_expense(user: str, expense_id: str);

def check_current(trip: Trip, expense: Expense);

def expense_view(expense: Expense) -> ExpenseView;

def expenses_of(trip: Trip) -> list[ExpenseView];

def new_trip(user: str, name: str, currency: str) -> Trip;

def join_by_code(user: str, code: str) -> Trip;

def leave(user: str, trip_id: str);

def trips_of(user: str) -> list[TripSummary];

def view_trip(user: str, trip_id: str) -> TripView;

def remind_owing(day: str) -> int;

def daily_reminders(day: str) -> int;

def reminders_of(user: str) -> list[ReminderView];

def dismiss(user: str, reminder_id: str);

def home_of(user: str) -> Home;
