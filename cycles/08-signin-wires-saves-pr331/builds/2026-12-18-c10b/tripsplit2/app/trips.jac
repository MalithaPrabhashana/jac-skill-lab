"""The trips graph: people, the trips they are members of, and the rules for who may see and change what."""

import random;
import time;
import from stdjac { jobj }

obj Problem(Exception) {}

node Registry {
    has trips_made: int = 0;
}

node Person {
    has user: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str,
        created: float,
        joins: int = 0,
        made: int = 0;
}

node Expense {
    has what: str,
        cents: int,
        exact: bool = False,
        seq: int = 0,
        created: float = 0.0;
}

node Payment {
    has cents: int,
        seq: int = 0,
        created: float = 0.0;
}

node Reminder {
    has text: str,
        cents: int,
        day: str,
        created: float = 0.0;
}

obj Tally {
    has paid: int = 0,
        owes: int = 0;
}

edge Knows: Registry --> Person {}

edge Lists: Registry --> Trip {}

edge Member: Person --> Trip {
    has seq: int = 0,
        reminded_day: str = "";
}

edge Reminds: Person --> Reminder {}

edge About: Reminder --> Trip {}

edge Holds: Trip --> Expense {}

edge PaidBy: Expense --> Person {}

edge Records: Trip --> Payment {}

edge Sender: Payment --> Person {}

edge Receiver: Payment --> Person {}

edge Share: Expense --> Person {
    has cents: int,
        seq: int = 0;
}

glob reminder_floor: int = 2000;

glob code_letters: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

def email_of(user: str) -> str;

def name_of(user: str) -> str;

def person(reg: Registry, user: str) -> Person;

def find_person(reg: Registry, user: str) -> Person | None;

def new_code(reg: Registry) -> str;

def member_trip(reg: Registry, user: str, trip_id: str) -> Trip;

def members(trip: Trip) -> list[Person];

def is_member(trip: Trip, user: str) -> bool;

def tallies(trip: Trip) -> dict[str, Tally];

def trip_balances(trip: Trip) -> dict[str, int];

def summary(trip: Trip, user: str) -> TripSummary;

def trips_of(reg: Registry, user: str) -> list[TripSummary];

def create_trip(reg: Registry, user: str, name: str, currency: str) -> TripSummary;

def join_trip(reg: Registry, user: str, code: str) -> TripSummary;

def leave_trip(reg: Registry, user: str, trip_id: str);

def trip_view(reg: Registry, user: str, trip_id: str) -> TripView;

def expense_view(exp: Expense) -> ExpenseView;

def payer_of(exp: Expense) -> Person;

def shares_of(exp: Expense) -> list[Share];

def found_expense(reg: Registry, user: str, expense_id: str) -> Expense;

def trip_of(exp: Expense) -> Trip;

def still_members(trip: Trip, exp: Expense);

def fill_expense(trip: Trip, exp: Expense, draft: ExpenseDraft);

def add_expense(reg: Registry, user: str, trip_id: str, draft: ExpenseDraft) -> TripView;

def edit_expense(reg: Registry, user: str, expense_id: str, draft: ExpenseDraft) -> TripView;

def delete_expense(reg: Registry, user: str, expense_id: str) -> TripView;

def sender_of(pay: Payment) -> Person;

def receiver_of(pay: Payment) -> Person;

def payment_view(pay: Payment) -> PaymentView;

def balance_views(trip: Trip) -> list[BalanceView];

def settle_views(trip: Trip) -> list[Transfer];

def record_payment(
    reg: Registry, user: str, trip_id: str, from_user: str, to_user: str, amount: str
) -> TripView;

def delete_payment(reg: Registry, user: str, payment_id: str) -> TripView;

def send_reminders(reg: Registry, day: str) -> int;

def reminders_of(reg: Registry, user: str) -> list[ReminderView];

def dismiss_reminder(reg: Registry, user: str, reminder_id: str) -> list[ReminderView];
