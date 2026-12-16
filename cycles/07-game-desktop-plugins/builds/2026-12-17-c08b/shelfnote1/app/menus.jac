"""The menus every Shelfnote window has: File, Edit with Find, View and Window, and File's Open Recent list."""

import webwindow;
import from webwindow { Item, Menu }

def menu_label(title: str) -> str;

def menus_for(recent: list[NoteInfo]) -> list[Menu];
