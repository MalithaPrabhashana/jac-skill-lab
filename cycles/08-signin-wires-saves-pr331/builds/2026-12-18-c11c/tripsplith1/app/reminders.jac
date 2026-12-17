"""The daily reminder: each member who owes more than 20.00 in a trip is told once a day, until they dismiss it.

The check runs hourly and makes at most one reminder per member, per trip, per day, so a restart never doubles one."""

import time;
import from stdjac { jobj, RemoteRejected }

glob OWED_OVER_CENTS: int = 2000;

def owed_reminders(trip_name: str, rows: list[Account]) -> dict[str, str];

def reminders_of(who: str) -> list[ReminderView];

def mark_dismissed(who: str, id: str);

@schedule(interval=3600.0)
def daily_reminders;
