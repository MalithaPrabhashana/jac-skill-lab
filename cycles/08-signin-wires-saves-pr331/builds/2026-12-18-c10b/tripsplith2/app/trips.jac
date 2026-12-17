"""The trips a person belongs to: their members, the expenses and payments in them, and the balances that decide leaving."""

import random;
import time;
import from stdjac { RemoteRejected, caller, jobj, remove }

node Trip {
    has name: str,
        currency: str,
        code: str;
}

node Member {
    has username: str,
        active: bool = True;
}

node Expense {
    has what: str,
        cents: int,
        at: float,
        kind: str = "expense";
}

edge Has: Trip --> Member {}

edge Holds: Trip --> Expense {}

edge Payer: Expense --> Member {}

edge Share: Expense --> Member {
    has cents: int = 0;
}

def random_code -> str;

def find_by_code(wanted: str) -> Trip | None;

def invite_code -> str;

def member_of(trip: Trip, who_is: str) -> Member | None;

def active_member_of(trip: Trip, who_is: str) -> Member | None;

def all_members(trip: Trip) -> list[Member];

def active_members(trip: Trip) -> list[Member];

def roster_of(trip: Trip) -> dict[str, Member];

def trip_for(who_is: str, id: str) -> Trip;

def trip_row(trip: Trip) -> TripRow;

def trips_of(who_is: str) -> list[TripRow];

def expenses_of(trip: Trip) -> list[Expense];

def expense_in(trip: Trip, expense_id: str) -> Expense;

def entries_of(trip: Trip) -> list[Entry];

def balances_of(trip: Trip) -> dict[str, int];

def balance_of(trip: Trip, who_is: str) -> int;

def balance_rows(trip: Trip) -> list[BalanceRow];

def expense_row(e: Expense) -> ExpenseRow;

def parse_amount(text: str) -> int;

def record(
    trip: Trip, what: str, amount: str, payer: str, among: list[str], exact: list[str], kind: str
) -> Expense;

def:prot my_trips -> list[TripRow];

def:prot create_trip(name: str, currency: str) -> TripRow;

def:prot join_trip(code: str) -> TripRow;

def:prot trip_detail(id: str) -> TripView;

def:prot leave_trip(id: str) -> bool;

def:prot add_expense(
    trip_id: str, what: str, amount: str, payer: str, among: list[str], exact: list[str]
) -> bool;

def:prot edit_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    among: list[str],
    exact: list[str],
) -> bool;

def:prot delete_expense(trip_id: str, expense_id: str) -> bool;

def:prot record_payment(trip_id: str, payer: str, payee: str, amount: str) -> bool;

node Reminder {
    has user: str,
        trip_id: str,
        text: str,
        cents: int;
}

def owes_enough(cents: int) -> bool;

def reminder_text(trip_name: str, cents: int) -> str;

def reminders_of(who_is: str) -> list[Reminder];

def refresh_reminders;

@schedule(interval=86400.0)
def daily_reminders;

def dismiss_for(who_is: str, id: str);

def:prot my_reminders -> list[NoticeRow];

def:prot dismiss_reminder(id: str) -> bool;
