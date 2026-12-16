"""The check of a plan file edited by hand: every problem in it, loops and names that do not exist among them."""
import json;
import os;
import re;
import from datetime { date }

obj Findings {
    has problems: list[str] = [],
        items: int = 0,
        people: int = 0,
        teams: int = 0;

    def add(text: str);
}

def is_text(v: any) -> bool;

def is_count(v: any) -> bool;

def good_date(v: any) -> bool;

def show(v: any) -> str;

def strong_parts(links: dict[str, list[str]]) -> list[list[str]];

def find_loops(links: dict[str, list[str]]) -> list[list[str]];

def check_plan(data: any) -> Findings;

def check_file(path: str) -> Findings;
