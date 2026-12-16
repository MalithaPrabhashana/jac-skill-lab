"""The table of the best five scores, each with a name and a date, and the file it is kept in between runs."""

import os;

glob MAX_SCORES: int = 5;

obj Entry {
    has name: str,
        score: int,
        date: str;
}

obj Scores {
    has entries: list[Entry] = [];

    def qualifies(score: int) -> bool;
    def add(name: str, score: int, date: str) -> int;
    def to_text -> str;
    def save(path: str) -> bool;
    static def from_text(text: str) -> Scores;
    static def load(path: str) -> Scores;
}

def clean_name(name: str) -> str;
def scores_path -> str;
