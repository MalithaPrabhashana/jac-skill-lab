"""Shelfnote's windows: it opens the kept notes, serves the pages on a thread of its own, and shows the main window.

The pages' calls carry the secret their window's URL gave them, so no other page in a browser can call the app.

Every window method runs on the main thread; what a server thread wants of a window it asks for through webwindow.later.
"""

import os;
import subprocess;
import sys;
import threading;
import webwindow;
import hmac;
import from stdjac { RemoteRejected, serve, stop_serving }
import from webwindow { Item, Menu, Window }

glob secret: str = os.urandom(24).hex(),
     kept: list[Store] = [],
     address: list[str] = [],
     heard_address: threading.Event = threading.Event(),
     main_window: list[Window] = [],
     note_windows: dict[int, Window] = {},
     menus_shown: list[str] = [];

def the_store -> Store;
def launch(args: list[str]) -> int;
def serve_only(at: str) -> int;
def url_of(path: str) -> str;
def allowed(key: str);
def show_main(then: str = "");
def main_closing(window: Window) -> bool;
def tell_all(what: str);
def open_note_window(note_id: int);
def note_closing(window: Window) -> bool;
def closing_anyway(note_id: int);
def saved_and_closing(note_id: int);
def close_note_windows(note_ids: list[int]);
def on_main(does: Callable[[], None]);
def menu_title(title: str) -> str;
def recent_items(recent: list[Note]) -> list[Item];
def menus_for(recent: list[Note]) -> list[Menu];
def refresh_menus;
def note_of_window(window: Window) -> int;
def on_chosen(window: Window, told: str);
def ask_main(what: str);
def note_dropped(window: Window, paths: list[str]);
def open_in_system(path: str) -> str;
def changed;
def listened(at: str);
def serving;
