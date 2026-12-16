"""Each signed-in writer's journal, kept under their own root: one entry a day, joined to the tags it carries."""

import from stdjac { RemoteRejected }

node Entry {
    has day: str,
        mood: int,
        note: str = "";
}

node Tag {
    has name: str;
}

edge Tagged: Entry --> Tag {}

def view_of(e: Entry) -> EntryView;

def find_entry(id: str) -> Entry;

def tag_named(called: str) -> Tag;

def drop_unused_tags;

def set_tags(e: Entry, tags: list[str]);

def:prot list_entries(tag: str = "") -> list[EntryView];

def:prot get_entry(id: str) -> EntryView;

def:prot all_tags -> list[str];

def:prot save_entry(id: str, day: str, mood: int, tags: list[str], note: str) -> EntryView;

def:prot delete_entry(id: str) -> bool;

def:prot entry_days -> dict[str, str];
