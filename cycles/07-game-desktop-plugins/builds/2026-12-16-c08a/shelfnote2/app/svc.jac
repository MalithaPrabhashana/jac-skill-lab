"""What the windows' pages may ask of Shelfnote, each call carrying the key the program gave its windows."""

import os;
import from stdjac { RemoteRejected }

def guard(given: str);
def refused(e: Exception) -> RemoteRejected;

def:pub list_shelves(k: str) -> list[Shelf];
def:pub make_shelf(k: str, name: str) -> Shelf;
def:pub rename_shelf(k: str, id: int, name: str) -> Shelf;
def:pub remove_shelf(k: str, id: int);

def:pub chosen_shelf(k: str) -> int;
def:pub choose_shelf(k: str, id: int);

def:pub shelf_notes(k: str, shelf_id: int) -> list[Note];
def:pub find_notes(k: str, words: str) -> list[Note];
def:pub make_note(k: str, shelf_id: int) -> Note;
def:pub remove_note(k: str, id: int);

def:pub open_note(k: str, id: int);
def:pub read_note(k: str, id: int) -> Note;
def:pub save_note(k: str, id: int, title: str, text: str) -> Note;
def:pub move_note(k: str, id: int, shelf_id: int) -> Note;
def:pub closed_note(k: str, id: int);

def:pub note_files(k: str, note_id: int) -> list[Attachment];
def:pub open_file(k: str, id: int);
def:pub remove_file(k: str, id: int);
