"""Each person's mood journal: their entries, kept under their own root, which no one else reaches.

Every endpoint is `:prot`, so it runs for a signed-in caller only, on that caller's own root. An
entry is found by its id among the caller's own entries, never by a global lookup, so one person
cannot read, change or delete another's entry even with its id. A person keeps one entry a day."""

import uuid;
import threading;
import from datetime { date, datetime, timezone }
import from stdjac { RemoteRejected }

glob writing: threading.Lock = threading.Lock();

node Entry {
    has eid: str,
        day: str,
        mood: int,
        tags: list[str] = [],
        note: str = "",
        made: str = "",
        changed: str = "";
}

obj EntryView {
    has id: str,
        day: str,
        mood: int,
        tags: list[str],
        note: str;
}

obj DayMood {
    has id: str,
        day: str,
        mood: int,
        tags: list[str];
}

def now_text -> str;

def view_of(e: Entry) -> EntryView;

def mine -> list[Entry];

def newest_first(entries: list[Entry]) -> list[Entry];

def find_mine(id: str) -> Entry | None;

def clean_day(day: str) -> str;

def clean_mood(mood: int) -> int;

def clean_tags(tags: list[str]) -> list[str];

def clean_note(note: str) -> str;

def day_taken(day: str, other_than: str) -> bool;

def:prot list_entries(tag: str = "") -> list[EntryView];

def:prot get_entry(id: str) -> EntryView | None;

def:prot entry_days -> list[DayMood];

def:prot all_tags -> list[str];

def:prot add_entry(day: str, mood: int, tags: list[str], note: str) -> EntryView;

def:prot update_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView;

def:prot delete_entry(id: str) -> bool;
