"""The library: every shelf, note and attachment, the notes opened lately, all saved to the data directory."""

import json;
import os;
import shutil;
import time;

glob RECENT_LIMIT: int = 5;

obj Library {
    has home: str,
        shelves: list[Shelf] = [],
        notes: list[Note] = [],
        recent: list[str] = [],
        chosen: str = "",
        next_id: int = 1;

    def load;
    def save;
    def fresh_id(prefix: str) -> str;
    def shelf(shelf_id: str) -> Shelf | None;
    def note(note_id: str) -> Note | None;
    def counted -> list[Shelf];
    def add_shelf(name: str) -> Shelf;
    def rename_shelf(shelf_id: str, name: str) -> Shelf;
    def delete_shelf(shelf_id: str);
    def choose(shelf_id: str);
    def add_note(shelf_id: str, title: str = "", text: str = "") -> Note;
    def shelf_for_new(beside: str = "") -> Shelf;
    def edit_note(note_id: str, title: str, text: str) -> Note;
    def move_note(note_id: str, shelf_id: str) -> Note;
    def delete_note(note_id: str);
    def notes_on(shelf_id: str) -> list[Note];
    def search(words: str) -> list[Note];
    def opened(note_id: str);
    def recent_notes -> list[Note];
    def attach(note_id: str, path: str) -> Attachment;
    def detach(note_id: str, attachment_id: str);
    def attachment_path(note_id: str, attachment_id: str) -> str;
}

def open_library(home: str) -> Library;

def clean_name(name: str, fallback: str) -> str;

def matches(note: Note, words: list[str]) -> bool;

def shelf_to_data(s: Shelf) -> dict[str, any];

def note_to_data(n: Note) -> dict[str, any];

def note_from_data(data: dict[str, any]) -> Note;
