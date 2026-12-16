"""The calls Shelfnote's pages make: shelves and notes read and changed in the store, and the windows told of it."""

def:pub all_shelves(key: str) -> list[Shelf];
def:pub shelf_notes(key: str, shelf_id: int) -> list[Note];
def:pub search_notes(key: str, words: str) -> list[Note];
def:pub make_shelf(key: str, name: str) -> Done;
def:pub rename_shelf(key: str, shelf_id: int, name: str) -> Done;
def:pub remove_shelf(key: str, shelf_id: int) -> Done;
def:pub make_note(key: str, shelf_id: int) -> Done;
def:pub read_note(key: str, note_id: int) -> Note | None;
def:pub save_note(key: str, note_id: int, title: str, text: str) -> Note | None;
def:pub move_note(key: str, note_id: int, shelf_id: int) -> Done;
def:pub remove_note(key: str, note_id: int) -> Done;
def:pub open_note(key: str, note_id: int);
def:pub note_closed(key: str, note_id: int);
def:pub note_files(key: str, note_id: int) -> list[Attachment];
def:pub open_file(key: str, attachment_id: int) -> Done;
def:pub remove_file(key: str, attachment_id: int) -> Done;
