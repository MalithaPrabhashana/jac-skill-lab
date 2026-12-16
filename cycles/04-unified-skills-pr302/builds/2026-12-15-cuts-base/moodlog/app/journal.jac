"""Each user's journal: their entries, kept under their own root, and the calls that list and change them."""

import re;
import from datetime { date }
import from stdjac { RemoteRejected, remove }

node Entry {
    has date: str,
        mood: int,
        tags: list[str] = [],
        note: str = "";
}

def clean_tags(tags: list[str]) -> list[str];

def check_fields(day: str, mood: int, note: str);

def view_of(e: Entry) -> EntryView;

def my_entries -> list[Entry];

def find_mine(id: str) -> Entry | None;

def taken_by(day: str, other_than: str) -> bool;

def:prot list_entries(tag: str = "") -> list[EntryView];

def:prot get_entry(id: str) -> EntryView | None;

def:prot add_entry(day: str, mood: int, tags: list[str], note: str) -> EntryView;

def:prot update_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView;

def:prot delete_entry(id: str) -> bool;

def:prot all_tags -> list[str];

def:prot entry_dates -> list[str];
