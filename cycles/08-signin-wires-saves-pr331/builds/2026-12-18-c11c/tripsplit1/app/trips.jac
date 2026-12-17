"""The Tripsplit server's endpoints: each works for the signed-in caller, on the trips they are a member of."""

import threading;
import time;
import from datetime { date }
import from stdjac { caller }

glob writing: threading.Lock = threading.Lock();

def me_of(p: Person) -> Me;

def card_of(p: Person, t: Trip) -> TripCard;

def when_text(at: float) -> str;

def expense_view(x: Expense) -> ExpenseView;

def view_of(p: Person, t: Trip) -> TripView;

def:prot me -> Me;

def:prot my_trips -> list[TripCard];

def:prot create_trip(name: str, currency: str) -> str;

def:prot join_trip(code: str) -> str;

def:prot trip(id: str) -> TripView;

def:prot leave_trip(id: str) -> bool;

def:prot save_expense(
    id: str,
    expense: str,
    what: str,
    amount: str,
    payer: str,
    among: list[str],
    exact: dict[str, str],
) -> TripView;

def:prot remove_expense(id: str, expense: str) -> TripView;

def:prot record_payment(id: str, sender: str, receiver: str, amount: str) -> TripView;

def:prot remove_payment(id: str, payment: str) -> TripView;

@schedule(interval=3600.0)
def remind_daily;

def reminder_views(p: Person) -> list[ReminderView];

def:prot my_reminders -> list[ReminderView];

def:prot dismiss_reminder(id: str) -> list[ReminderView];
