"""What the windows' pages may ask of the desktop program: the shelves and notes, and changes to them."""

import os;

def:pub overview -> Overview;

def:pub notes_on(shelf_id: str) -> list[Note];

def:pub search_notes(words: str) -> list[Note];

def:pub choose_shelf(shelf_id: str);

def:pub add_shelf(name: str) -> Shelf;

def:pub rename_shelf(shelf_id: str, name: str) -> Shelf;

def:pub delete_shelf(shelf_id: str);

def:pub add_note(shelf_id: str) -> Note;

def:pub move_note(note_id: str, shelf_id: str) -> Note;

def:pub delete_note(note_id: str);

def:pub open_note(note_id: str);

def:pub note(note_id: str) -> Note | None;

def:pub save_note(note_id: str, title: str, text: str) -> Note;

def:pub open_attachment(note_id: str, attachment_id: str);

def:pub remove_attachment(note_id: str, attachment_id: str) -> Note;
