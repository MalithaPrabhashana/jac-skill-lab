"""The graph queries behind Tripsplit: the signed-in person, their trips and expenses, and what each owes."""

import from stdjac { RemoteRejected, caller, remove }

import time;

obj Draft {
    has what: str,
        cents: int,
        payer: Person,
        sharers: list[Person],
        parts: list[int],
        equal: bool,
        payment: bool = False;
}

def my_person(called: str) -> Person;

def me_now -> Person;

def trip_for(me: Person, trip_id: str) -> Trip;

def trips_of(me: Person) -> list[Trip];

def members_of(trip: Trip) -> list[Person];

def is_member(trip: Trip, who: Person) -> bool;

def expenses_of(trip: Trip) -> list[Expense];

def newest_first(items: list[Expense]) -> list[Expense];

def expense_for(trip: Trip, expense_id: str) -> Expense;

def payer_of(e: Expense) -> Person;

def shares_of(e: Expense) -> list[Share];

def share_of(s: Share) -> Person;

def put_expense(trip: Trip, e: Expense | None, d: Draft) -> Expense;

def drop_expense(e: Expense);

def paid_in(me: Person, trip: Trip) -> int;

def owed_in(me: Person, trip: Trip) -> int;

def balance_in(me: Person, trip: Trip) -> int;
