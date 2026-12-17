"""The kept graph and its rules: people, trips, expenses, payments and reminders, each change checked before it is made."""

import random;
import re;
import time;
import from stdjac { jobj, remove, RemoteRejected }

node Person {
    has user: str,
        email: str,
        name: str = "";
}

node Trip {
    has name: str,
        currency: str,
        code: str,
        created: float = 0.0,
        joined: int = 0,
        entries: int = 0;
}

node Expense {
    has what: str,
        amount: int,
        created: float = 0.0,
        seq: int = 0,
        exact: bool = False;
}

node Payment {
    has amount: int,
        created: float = 0.0,
        seq: int = 0;
}

node Reminder {
    has text: str,
        trip: str,
        day: str,
        created: float = 0.0,
        dismissed: bool = False;
}

edge Member: Person --> Trip {
    has seq: int = 0;
}

edge Holds: Trip --> Expense {}

edge PaidBy: Expense --> Person {}

edge Owes: Expense --> Person {
    has cents: int = 0;
}

edge Logs: Trip --> Payment {}

edge Sends: Payment --> Person {}

edge Gets: Payment --> Person {}

edge Reminds: Person --> Reminder {}

obj Tally {
    has paid: int = 0,
        owes: int = 0;
}

glob REMIND_OVER: int = 2000;

glob CODE_LETTERS: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

def email_of(uid: str) -> str;

def person_for(uid: str) -> Person;

def trips_of(p: Person) -> list[Trip];

def fresh_code -> str;

def new_trip(p: Person, name: str, currency: str) -> Trip;

def add_member(p: Person, t: Trip);

def join_by_code(p: Person, code: str) -> Trip;

def trip_for(p: Person, id: str) -> Trip;

def members_of(t: Trip) -> list[Person];

def read_amount(text: str) -> int;

def current_member(t: Trip, uid: str) -> Person;

def shares_for(
    t: Trip, amount: int, among: list[str], exact: dict[str, str]
) -> list[tuple[Person, int]];

def write_expense(
    x: Expense, t: Trip, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
);

def add_expense(
    t: Trip, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
) -> Expense;

def edit_expense(
    t: Trip, id: str, what: str, amount: str, payer: str, among: list[str], exact: dict[str, str]
) -> Expense;

def delete_expense(t: Trip, id: str);

def expense_for(t: Trip, id: str) -> Expense;

def expenses_of(t: Trip) -> list[Expense];

def payer_of(x: Expense) -> Person;

def shares_of(x: Expense) -> list[tuple[Person, int]];

def add_payment(t: Trip, sender: str, receiver: str, amount: str) -> Payment;

def delete_payment(t: Trip, id: str);

def payment_for(t: Trip, id: str) -> Payment;

def payments_of(t: Trip) -> list[Payment];

def sender_of(x: Payment) -> Person;

def receiver_of(x: Payment) -> Person;

def settle_plan(t: Trip) -> list[tuple[str, str, int]];

def tallies_of(t: Trip) -> dict[str, Tally];

def balances_of(t: Trip) -> dict[str, int];

def leave(p: Person, t: Trip);

def remind_debtors(today: str) -> int;

def reminders_of(p: Person) -> list[Reminder];

def dismiss(p: Person, id: str);
