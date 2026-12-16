"""What Shelfnote keeps: shelves, their notes, the notes' attachments and the notes opened lately, under one directory."""

import os;
import shutil;
import sqlite3;
import threading;
import time;
import from stdjac { data_dir }

glob RECENT_KEPT: int = 5;

glob the_store: Store | None = None;

glob opening: threading.Lock = threading.Lock();

glob SCHEMA: str = """
CREATE TABLE IF NOT EXISTS shelf (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    name TEXT NOT NULL
);
CREATE TABLE IF NOT EXISTS note (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    shelf_id INTEGER NOT NULL REFERENCES shelf(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    body TEXT NOT NULL,
    changed REAL NOT NULL
);
CREATE TABLE IF NOT EXISTS attachment (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    note_id INTEGER NOT NULL REFERENCES note(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    size INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS recent (
    note_id INTEGER PRIMARY KEY REFERENCES note(id) ON DELETE CASCADE,
    place INTEGER NOT NULL
);
""";

obj Store {
    has folder: str,
        lock: threading.Lock postinit;

    def postinit;

    def db_path -> str;

    def files_folder -> str;

    def connect -> sqlite3.Connection;

    def shelves -> list[Shelf];

    def shelf(shelf_id: int) -> Shelf | None;

    def add_shelf(name: str) -> Shelf;

    def rename_shelf(shelf_id: int, name: str) -> Shelf;

    def delete_shelf(shelf_id: int);

    def notes(shelf_id: int) -> list[NoteInfo];

    def note(note_id: int) -> Note | None;

    def must_note(note_id: int) -> Note;

    def add_note(shelf_id: int, title: str = "", text: str = "") -> Note;

    def edit_note(note_id: int, title: str, text: str) -> Note;

    def move_note(note_id: int, shelf_id: int) -> Note;

    def write_note(note_id: int, sql: str, values: tuple[any, ...]);

    def delete_note(note_id: int);

    def search(words: str) -> list[NoteInfo];

    def opened(note_id: int);

    def recent -> list[NoteInfo];
    def clear_recent;
    def shelf_for_new_note(shelf_id: int) -> int;

    def attach(note_id: int, path: str) -> Attachment;
    def attach_all(note_id: int, paths: list[str]) -> list[str];

    def attachments(note_id: int) -> list[Attachment];

    def attachment(attachment_id: int) -> Attachment | None;

    def attachment_path(attachment_id: int) -> str;

    def remove_attachment(attachment_id: int);

    def drop_files(attachment_id: int);
}

def shelf_name(name: str) -> str;

def snippet_of(text: str) -> str;

def info_of(r: tuple[any, ...]) -> NoteInfo;

def shared_store -> Store;
