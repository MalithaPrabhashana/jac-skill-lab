"""Tripsplit's endpoints: each needs a signed-in caller and acts for them alone."""

import threading;
import time;
import from stdjac { RemoteRejected, caller }

glob guard: threading.Lock = threading.Lock();

def registry -> Registry;

def:prot whoami -> Me;

def:prot my_trips -> list[TripSummary];

def:prot new_trip(name: str, currency: str) -> TripSummary;

def:prot join_by_code(code: str) -> TripSummary;

def:prot leave(trip_id: str) -> bool;

def:prot get_trip(trip_id: str) -> TripView;

def:prot new_expense(trip_id: str, draft: ExpenseDraft) -> TripView;

def:prot change_expense(expense_id: str, draft: ExpenseDraft) -> TripView;

def:prot drop_expense(expense_id: str) -> TripView;

def:prot new_payment(trip_id: str, from_user: str, to_user: str, amount: str) -> TripView;

def:prot drop_payment(payment_id: str) -> TripView;

def:prot my_reminders -> list[ReminderView];

def:prot dismiss(reminder_id: str) -> list[ReminderView];

@schedule(interval=3600.0)
def daily_reminders;
