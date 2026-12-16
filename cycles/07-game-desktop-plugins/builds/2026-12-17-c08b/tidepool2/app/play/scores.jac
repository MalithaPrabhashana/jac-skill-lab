"""The best five scores with their names and dates, read from and written to a JSON file between runs."""

import json;
import os;
import from datetime { date, datetime, timedelta, timezone }

glob KEEP: int = 5,
     NAME_LEN: int = 3;

obj ScoreEntry {
    has name: str,
        score: int,
        day: str;
}

obj HighScores {
    has entries: list[ScoreEntry] = [],
        path: str = "";

    def qualifies(score: int) -> bool;
    def add(row: ScoreEntry) -> int;
    def to_text -> str;
    def save -> bool;
}

def scores_from_text(text: str) -> list[ScoreEntry];
def load_scores(path: str) -> HighScores;
def today -> str;
def clean_name(text: str) -> str;
