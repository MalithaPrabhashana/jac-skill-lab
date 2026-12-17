"""The calls a signed-in person makes: their profile, trips, expenses and payments, and joining or leaving a trip."""

import from stdjac { RemoteRejected, caller, remove }

import random;

import time;

def trip_row(t: Trip) -> TripRow;

def fresh_code -> str;

def read_amount(text: str) -> int;

def member_by_id(trip: Trip, mid: str) -> Person;

def expense_line(e: Expense) -> ExpenseLine;

def member_line(p: Person, trip: Trip) -> MemberLine;

def:prot ensure_me(name: str) -> Profile;

def:prot my_trips -> list[TripRow];

def:prot create_trip(name: str, currency: str) -> TripRow;

def:prot join_trip(code: str) -> TripRow;

def:prot trip_page(trip_id: str) -> TripView;

def:prot leave_trip(trip_id: str) -> bool;

def:prot save_expense(
    trip_id: str,
    expense_id: str,
    what: str,
    amount: str,
    payer_id: str,
    equal: bool,
    shares: dict[str, str],
) -> ExpenseLine;

def:prot delete_expense(trip_id: str, expense_id: str) -> bool;

def:prot record_payment(trip_id: str, payer_id: str, payee_id: str, amount: str) -> ExpenseLine;

def:prot my_reminders -> list[NoticeLine];

def:prot dismiss_reminder(notice_id: str) -> bool;
