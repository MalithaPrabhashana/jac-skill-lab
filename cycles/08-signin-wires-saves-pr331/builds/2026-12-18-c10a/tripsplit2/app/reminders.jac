"""The daily reminder: once a day, each member owing more than 20.00 in a trip is told so on their home page."""

import datetime;
import from stdjac { RemoteRejected, jobj, remove }

glob REMIND_OVER: int = 2000;

node Reminder {
    has cents: int,
        day: str;
}

edge Reminds: Person --> Reminder {}

edge About: Reminder --> Trip {}

node Daily {
    has day: str = "";
}

def today -> str;

def remind_all(day: str) -> int;

def remind(p: Person, t: Trip, cents: int, day: str);

def reminders_of(p: Person) -> list[Reminder];

def trip_of(r: Reminder) -> Trip;

def notice_of(r: Reminder) -> Notice;

def dismiss(p: Person, id: str);

@schedule(interval=3600.0)
def daily_reminders;

def:prot my_reminders -> list[Notice];

def:prot dismiss_reminder(id: str) -> list[Notice];
