"""Shelfnote's kept data: shelves, their notes, the notes opened lately and their attachments, in one SQLite file.

Every change is written to the file at once, so closing the app loses nothing. A Store may be used
from any thread: each call holds its lock.
"""

import os;
import shutil;
import sqlite3;
import sys;
import threading;
import time;

glob RECENT_KEPT: int = 5;

obj Store {
    has home: str,
        db: sqlite3.Connection,
        lock: threading.Lock;

    def shelves -> list[Shelf];
    def shelf(shelf_id: int) -> Shelf | None;
    def add_shelf(name: str) -> Shelf;
    def rename_shelf(shelf_id: int, name: str) -> Shelf;
    def delete_shelf(shelf_id: int);
    def notes(shelf_id: int) -> list[Note];
    def note(note_id: int) -> Note | None;
    def add_note(shelf_id: int, title: str = "", text: str = "") -> Note;
    def edit_note(note_id: int, title: str, text: str) -> Note;
    def move_note(note_id: int, shelf_id: int) -> Note;
    def delete_note(note_id: int);
    def search(words: str) -> list[Note];
    def opened(note_id: int);
    def recent -> list[Note];
    def attach(note_id: int, source: str) -> Attachment;
    def attachments(note_id: int) -> list[Attachment];
    def attachment(attachment_id: int) -> Attachment | None;
    def attach_paths(note_id: int, paths: list[str]) -> list[str];
    def detach(attachment_id: int);
    def close;
    def _shelf_name(name: str, other_than: int) -> str;
    def _must_shelf(shelf_id: int);
    def _must_note(note_id: int) -> Note;
    def _drop_files(note_ids: list[int]);
}

def open_store(home: str) -> Store;
def default_home -> str;
def clean_name(name: str) -> str;
def note_of(row: any) -> Note;
def attachment_of(home: str, row: any) -> Attachment;
def matches(note: Note, words: list[str]) -> bool;
def drop_problem(refused: list[str]) -> str;
