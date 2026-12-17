"""The graph's kinds of thing: people, trips, memberships, and each trip's expenses and payments."""

import threading;
import secrets;
import time;
import from stdjac { RemoteRejected, jobj, remove }

node Person {
    has user: str,
        email: str = "";
}

node Trip {
    has name: str,
        currency: str,
        code: str,
        notes: list[str] = [],
        reminded_on: str = "";
}

node Expense {
    has what: str,
        cents: int,
        payer: str,
        shares: dict[str, int],
        when: int,
        kind: str = "expense";
}

edge Member: Person --> Trip {}

edge Holds: Trip --> Expense {}

glob book: threading.Lock = threading.Lock();

def person_of(who: str) -> Person;

def trips_of(who: str) -> list[Trip];

def is_member(who: str, trip: Trip) -> bool;

def members_of(trip: Trip) -> list[Person];

def member_users(trip: Trip) -> list[str];

def display_name(p: Person) -> str;

def name_of(trip: Trip, who: str) -> str;

def trip_for(who: str, trip_id: str) -> Trip;

def fresh_code -> str;

def new_trip(who: str, name: str, currency: str) -> Trip;

def join_by_code(who: str, invite: str) -> Trip;

def drop_membership(who: str, trip: Trip);

def claim_email(who: str, address: str) -> str;

def expenses_of(trip: Trip) -> list[Expense];

def expense_of(trip: Trip, expense_id: str) -> Expense;

def add_expense(trip: Trip, what: str, cents: int, payer: str, shares: dict[str, int]) -> Expense;

def add_payment(trip: Trip, payer: str, payee: str, cents: int) -> Expense;

def remove_expense(trip: Trip, expense_id: str);

def balances_of(trip: Trip) -> dict[str, int];

def balance_of(trip: Trip, who: str) -> int;

def breakdown_of(trip: Trip) -> dict[str, list[int]];

glob threshold_cents: int = 2000;

@schedule(interval=86400.0)
def daily_reminders;

def notes_of(who: str) -> list[tuple[str, str]];

def dismiss(who: str, trip: Trip);

def remind_everyone(today: str) -> int;
