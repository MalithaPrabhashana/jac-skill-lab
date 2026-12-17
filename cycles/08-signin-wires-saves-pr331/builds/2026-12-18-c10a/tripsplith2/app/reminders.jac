"""The daily reminder: a note for each member who owes more than 20.00 in a trip, kept until they dismiss it."""

import from stdjac { caller, jobj, remove }
import time;

@schedule(interval=86400.0)
def daily_reminders;

def now_us -> int;

def find_account(who: str) -> Account | None;

def sync_trip(t: Trip);

def still_in(trip_id: str, who: str) -> bool;

def reminder_named(reminder_id: str) -> Reminder;

def reminders_view(who: str) -> list[ReminderRow];

def dismiss_for(who: str, reminder_id: str);

def:prot my_reminders -> list[ReminderRow];

def:prot dismiss_reminder(reminder_id: str) -> Outcome;
