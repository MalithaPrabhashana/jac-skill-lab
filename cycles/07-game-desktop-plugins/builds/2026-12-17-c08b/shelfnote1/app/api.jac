"""What the windows' pages ask of Shelfnote: shelves and notes to list, make, change and delete."""

import from stdjac { RemoteRejected }

def refused(e: Exception) -> RemoteRejected;

def:pub list_shelves -> list[Shelf];

def:pub add_shelf(name: str) -> Shelf;

def:pub rename_shelf(shelf_id: int, name: str) -> Shelf;

def:pub delete_shelf(shelf_id: int);

def:pub shelf_notes(shelf_id: int) -> list[NoteInfo];

def:pub find_notes(words: str) -> list[NoteInfo];

def:pub add_note(shelf_id: int) -> Note;

def:pub get_note(note_id: int) -> Note | None;

def:pub save_note(note_id: int, title: str, text: str) -> Note;

def:pub move_note(note_id: int, shelf_id: int) -> Note;

def:pub delete_note(note_id: int);

def:pub open_note(note_id: int) -> bool;

def:pub note_window_done(note_id: int);

def:pub list_attachments(note_id: int) -> list[Attachment];

def:pub open_attachment(attachment_id: int);

def:pub remove_attachment(attachment_id: int);
