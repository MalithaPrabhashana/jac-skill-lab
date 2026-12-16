"""The desktop side of Shelfnote: the library it opens, its windows and their menus, and telling them what changed."""

import os;
import subprocess;
import sys;
import threading;
import webwindow;
import from webwindow { Item, Menu, Window }

glob library: Library = Library(home=""),
     lock: threading.Lock = threading.Lock(),
     base_url: str = "",
     main_window: Window | None = None,
     note_windows: dict[str, Window] = {},
     CLOSE_GRACE: float = 0.6;

def data_home -> str;

def start(home: str, url: str);

def on_loop(does: Callable[[], None]);

def recent_title(n: Note) -> str;

def menus_for(recent: list[Note]) -> list[Menu];

def current_menus -> list[Menu];

def heard(window: Window, told: str);

def new_note_from(window: Window);

def new_shelf;

def find;

def open_main(query: str = "");

def main_closing(window: Window) -> bool;

def note_of(window: Window) -> str;

def show_note(note_id: str);

def note_closing(window: Window) -> bool;

def close_notes(note_ids: list[str]);

def note_dropped(window: Window, paths: list[str]);

def main_dropped(window: Window, paths: list[str]);

def opener(path: str) -> list[str];

def open_file(path: str);

def tell_all(what: str, value: any = None);

def changed;
