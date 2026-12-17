"""The server: every endpoint Tripsplit's pages call, each for a signed-in person."""

import time;
import from stdjac { caller }

def:prot whoami -> str;

def:prot my_home -> Home;

def:prot create_trip(name: str, currency: str) -> str;

def:prot join_trip(code: str) -> str;

def:prot leave_trip(trip_id: str) -> bool;

def:prot get_trip(trip_id: str) -> TripView;

def:prot add_expense(
    trip_id: str, what: str, amount: str, payer: str, sharers: list[str], exact: list[str] = []
) -> str;

def:prot edit_expense(
    expense_id: str, what: str, amount: str, payer: str, sharers: list[str], exact: list[str] = []
) -> bool;

def:prot delete_expense(expense_id: str) -> bool;

def:prot add_payment(trip_id: str, from_id: str, to_id: str, amount: str) -> str;

def:prot delete_payment(payment_id: str) -> bool;

def:prot dismiss_reminder(reminder_id: str) -> bool;

@schedule(interval=3600.0)
def remind_daily;
