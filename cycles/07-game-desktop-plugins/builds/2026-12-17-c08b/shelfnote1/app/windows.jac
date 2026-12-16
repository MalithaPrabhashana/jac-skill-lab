"""Shelfnote's windows: the server their pages call, the main and note windows, their menus, and what they are told."""

import sys;
import threading;
import webwindow;
import from stdjac { serve, stop_serving }
import from webwindow { Menu, Window }

glob CLOSE_WAIT: float = 3.0;

glob base: str = "";

glob listening: threading.Event = threading.Event();

glob windowed: bool = False;

glob main_window: Window | None = None;

glob note_windows: dict[int, Window] = {};

def heard_address(at: str);

def serving;

def start;

def current_menus -> list[Menu];

def refresh_menus;

def open_main(asked: str);

def main_closing(window: Window) -> bool;

def open_note(note_id: int);

def chosen(window: Window, told: str);

def new_note_from(window: Window);

def note_of(window: Window) -> int;

def note_closing(window: Window) -> bool;

def close_note(note_id: int);

def open_windows -> list[Window];

def on_loop(does: Callable[[], None]) -> bool;

def tell_all(what: str);

def show_note(note_id: int) -> bool;

def note_saved_to_close(note_id: int);

def notes_gone(note_ids: list[int]);

def ignore_drop(window: Window, paths: list[str]);

def note_dropped(window: Window, paths: list[str]);
