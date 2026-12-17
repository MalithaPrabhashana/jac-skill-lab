"""Trips and their members: making a trip, joining one by its invite code, viewing it and leaving it.

Each rule takes the one person asking, and only a member of a trip may see or change it."""

import from stdjac { jobj, RemoteRejected }
import random;

glob CODE_LETTERS: str = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789";

def find_person(who: str) -> Person | None;

def person_of(who: str) -> Person;

def is_member(who: str, trip: Trip) -> bool;

def members_of(trip: Trip) -> list[str];

def trip_of(who: str, id: str) -> Trip;

def trips_of(who: str) -> list[Trip];

def new_code -> str;

def create_trip(who: str, name: str, currency: str) -> Trip;

def join_by_code(who: str, code: str) -> Trip;

def card_of(trip: Trip) -> TripCard;

def view_of(who: str, id: str) -> TripView;

def quit_trip(who: str, id: str);
