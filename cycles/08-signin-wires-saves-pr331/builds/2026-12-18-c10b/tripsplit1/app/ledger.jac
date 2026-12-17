"""The Tripsplit server: people, their trips, expenses, payments and reminders, kept under the shared root."""

import random;
import threading;
import time;
import from stdjac { RemoteRejected, caller, jobj, remove }

glob guard: threading.Lock = threading.Lock(),
     OWING_LIMIT: int = 2000,
     CODE_LETTERS: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789",
     CURRENCIES: list[str] = [
         "EUR",
         "USD",
         "GBP",
         "JPY",
         "CHF",
         "AUD",
         "CAD",
         "INR",
         "LKR",
         "SEK",
         "NOK",
         "DKK",
         "PLN",
         "CZK",
         "THB",
         "SGD",
         "NZD",
         "MXN",
         "BRL",
         "ZAR",
     ];

node Person {
    has account: str,
        email: str;
}

node Trip {
    has name: str,
        currency: str,
        code: str,
        made: float,
        seq: int = 0;
}

node Expense {
    has what: str,
        cents: int,
        exact: bool,
        made: float,
        num: int;
}

node Payment {
    has cents: int,
        made: float,
        num: int;
}

node Reminder {
    has trip_id: str,
        text: str,
        day: str,
        dismissed: bool = False;
}

edge Member: Trip --> Person {
    has joined: int;
}

edge Logged: Trip --> Expense | Payment {}

edge PaidBy: Expense | Payment --> Person {}

edge Owes: Expense | Payment --> Person {
    has cents: int;
}

edge Told: Person --> Reminder {}

obj Tally {
    has paid: int = 0,
        share: int = 0,
        sent: int = 0,
        received: int = 0;

    def balance -> int;
}

def:pub account_for(email: str) -> str;

def email_of(account: str) -> str;

def person_of(account: str) -> Person;

def members_of(trip: Trip) -> list[Person];

def is_member(trip: Trip, person: Person) -> bool;

def trip_of(account: str, trip_id: str) -> Trip;

def new_code -> str;

def new_trip(account: str, name: str, currency: str) -> Trip;

def join_by_code(account: str, code: str) -> Trip;

def leave(account: str, trip_id: str);

def tallies(trip: Trip) -> dict[str, Tally];

def names_in(people: list[Person]) -> dict[str, str];

def cents_of(text: str, label: str) -> int;

def member_by_id(trip: Trip, person_id: str) -> Person;

def entry_of(trip: Trip, entry_id: str) -> Expense | Payment;

def save_expense(
    account: str,
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> Expense;

def drop_entry(account: str, trip_id: str, entry_id: str);

def record_payment(account: str, trip_id: str, from_id: str, to_id: str, amount: str) -> Payment;

def settle_up(trip: Trip, names: dict[str, str]) -> list[TransferView];

def entries_of(trip: Trip, names: dict[str, str]) -> list[EntryView];

def send_reminders(day: str) -> int;

def dismiss(account: str, reminder_id: str);

def home_of(account: str) -> HomeView;

def view_of(account: str, trip_id: str) -> TripView;

@schedule(interval=3600.0)
def daily_reminders;

def:prot dismiss_reminder(reminder_id: str) -> bool;

def:prot whoami -> str;

def:prot currencies -> list[str];

def:prot home -> HomeView;

def:prot create_trip(name: str, currency: str) -> str;

def:prot join_trip(code: str) -> str;

def:prot leave_trip(trip_id: str) -> bool;

def:prot open_trip(trip_id: str) -> TripView;

def:prot add_expense(
    trip_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> str;

def:prot edit_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    sharer_ids: list[str],
    exact: dict[str, str],
) -> str;

def:prot delete_entry(trip_id: str, entry_id: str) -> bool;

def:prot pay(trip_id: str, from_id: str, to_id: str, amount: str) -> str;
