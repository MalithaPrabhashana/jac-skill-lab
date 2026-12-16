"""The desktop side of Shelfnote: the store it opened, its windows, and the news it tells their pages."""

import os;
import secrets;
import subprocess;
import sys;
import threading;
import webwindow;
import from webwindow { Menu, Window }

glob books: Store = Store(),
     base: str = "",
     key: str = "",
     main_window: Window | None = None,
     note_windows: dict[int, Window] = {},
     closing_asked: set[int] = set(),
     CLOSE_WAIT: float = 2.0,
     menus_shown: list[str] = [];

def start(at: str, granted: str);
def grant(at: str, granted: str);
def admits(given: str) -> bool;
def page_url(path: str) -> str;
def window_name(note_id: int) -> str;
def window_title(title: str) -> str;

def show_main(intent: str = "");
def main_closing(window: Window) -> bool;

def show_note(id: int);
def note_closing(window: Window) -> bool;
def note_of(window: Window) -> int;
def let_close(id: int);
def close_note(id: int);
def retitle_note(id: int, title: str);

def chosen(window: Window, told: str);
def new_note_here;
def current_menus -> list[Menu];
def refresh_menus;

def note_dropped(window: Window, paths: list[str]);
def main_dropped(window: Window, paths: list[str]);
def attach_all(note_id: int, paths: list[str]) -> list[str];
def opener_for(platform: str) -> list[str];
def open_with_system(path: str);

def soon(does: Callable[[], None]);
def changed;
def tell_all(what: str, value: any = None);
def open_windows -> list[Window];
