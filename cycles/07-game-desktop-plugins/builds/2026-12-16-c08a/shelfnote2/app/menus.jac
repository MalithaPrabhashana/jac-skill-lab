"""Shelfnote's menu bar: File, with Open Recent, and Edit, with Find, beside the platform's View and Window."""

import webwindow;
import from webwindow { Item, Menu }

glob RECENT_TOLD: str = "recent:",
     LABEL_LONGEST: int = 40;

def build_menus(recent: list[Note]) -> list[Menu];
def recent_label(n: Note) -> str;
def recent_told(told: str) -> int;
def recent_signature(recent: list[Note]) -> list[str];
