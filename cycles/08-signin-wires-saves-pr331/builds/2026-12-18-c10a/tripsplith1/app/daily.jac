"""The daily reminder: each member who owes more than 20.00 in a trip is told so, once a day, until they dismiss it."""

import time;

def remind_trip(trip: Trip, day: str) -> int;

@schedule(interval=86400.0)
def daily_reminders;
