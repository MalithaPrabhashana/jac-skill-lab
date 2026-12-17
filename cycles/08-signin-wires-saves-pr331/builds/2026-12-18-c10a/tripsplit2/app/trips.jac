"""Trips and their members: making a trip, joining it by its invite code, and the guard that keeps a trip to its members."""

import secrets;
import time;
import from stdjac { RemoteRejected, jobj }

glob CODE_LETTERS: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789",
     CURRENCIES: list[str] = [
         "EUR",
         "USD",
         "GBP",
         "CHF",
         "CAD",
         "AUD",
         "NZD",
         "SEK",
         "NOK",
         "DKK",
         "PLN",
         "CZK",
         "INR",
         "LKR",
         "SGD",
         "ZAR",
         "MXN",
         "BRL",
     ];

node Trip {
    has name: str,
        currency: str,
        code: str,
        made: float = 0.0;
}

edge Member: Person --> Trip {
    has joined: float = 0.0;
}

def new_code -> str;

def plain_code(code: str) -> str;

def shown_code(code: str) -> str;

def new_trip(p: Person, name: str, currency: str) -> Trip;

def join_by_code(p: Person, code: str) -> Trip;

def trips_of(p: Person) -> list[Trip];

def members_of(t: Trip) -> list[Person];

def is_member(p: Person, t: Trip) -> bool;

def trip_for(p: Person, id: str) -> Trip;

def:prot currencies -> list[str];
