"""The server actions on trips: join and leave them, record and change their expenses, for a signed-in member."""

import from stdjac { caller, jobj, remove }
import from random { choice }
import time;

glob letters: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789",
     max_people: int = 12;

def now_us -> int;

def account_named(who: str) -> Account;

def trip_named(trip_id: str) -> Trip;

def expense_named(expense_id: str) -> Expense;

def trip_of(e: Expense) -> Trip;

def members_of(trip: Trip) -> list[str];

def require_member(trip: Trip, who: str);

def lines_of(trip: Trip) -> list[Line];

def balance_of(trip: Trip, who: str) -> int;

def new_code -> str;

def make_trip(who: str, name: str, currency: str) -> str;

def join_by_code(who: str, invite: str) -> str;

def trips_of(who: str) -> list[Trip];

def leave_trip_for(who: str, trip_id: str);

def expense_plan(
    trip: Trip,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> tuple[str, int, list[Share]];

def make_expense(
    who: str,
    trip_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> str;

def change_expense(
    who: str,
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> str;

def drop_expense(who: str, expense_id: str);

def expense_row(e: Expense) -> ExpenseRow;

def view_for(trip_id: str, who: str) -> TripView;

def:prot my_trips -> list[TripCard];

def:prot create_trip(name: str, currency: str) -> Outcome;

def:prot join_trip(invite: str) -> Outcome;

def:prot trip_view(trip_id: str) -> TripView;

def:prot leave_trip(trip_id: str) -> Outcome;

def:prot add_expense(
    trip_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> Outcome;

def:prot edit_expense(
    expense_id: str,
    what: str,
    amount: str,
    payer: str,
    mode: str,
    among: list[str],
    exact: dict[str, str],
) -> Outcome;

def:prot delete_expense(expense_id: str) -> Outcome;

def signed(cents: int) -> str;

def member_row(r: Row, current: bool) -> MemberRow;

def people_of(trip: Trip) -> list[str];

def payment_row(p: Payment) -> PaymentRow;

def make_payment(who: str, trip_id: str, payer: str, payee: str, amount: str) -> str;

def:prot record_payment(trip_id: str, payer: str, payee: str, amount: str) -> Outcome;

def books_of(trip: Trip) -> list[Row];
