"""The store: shelves, notes, attachments and recently opened notes, kept in SQLite in a data directory."""

import os;
import shutil;
import sqlite3;
import sys;
import threading;
import time;

glob RECENT_KEPT: int = 5;

obj StoreClosed(Exception) {}

obj Store {
    has home: str = "",
        db: sqlite3.Connection | None = None,
        lock: threading.RLock = threading.RLock();

    def open(home: str);
    def close;
    def conn -> sqlite3.Connection;

    def shelves -> list[Shelf];
    def shelf(id: int) -> Shelf;
    def add_shelf(name: str) -> Shelf;
    def rename_shelf(id: int, name: str) -> Shelf;
    def delete_shelf(id: int);
    def first_shelf -> Shelf;

    def notes(shelf_id: int) -> list[Note];
    def note(id: int) -> Note;
    def has_note(id: int) -> bool;
    def add_note(shelf_id: int, title: str = "", text: str = "") -> Note;
    def edit_note(id: int, title: str, text: str) -> Note;
    def move_note(id: int, shelf_id: int) -> Note;
    def delete_note(id: int);
    def search(words: str) -> list[Note];

    def opened(id: int);
    def recent -> list[Note];

    def attach(note_id: int, path: str) -> Attachment;
    def attachments(note_id: int) -> list[Attachment];
    def attachment(id: int) -> Attachment;
    def attachment_path(id: int) -> str;
    def detach(id: int);

    def setting(name: str, fallback: str = "") -> str;
    def set_setting(name: str, value: str);
}

def data_dir -> str;

def clean_name(name: str) -> str;

def note_of(row: any) -> Note;
