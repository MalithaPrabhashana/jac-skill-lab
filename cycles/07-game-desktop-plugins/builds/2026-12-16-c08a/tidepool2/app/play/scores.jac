"""The high-score table: the best five scores with a name and a date, and keeping them in a file between runs."""

import json;
import os;

glob TABLE_SIZE: int = 5,
     SCORES_FILE: str = "tidepool-scores.json";

obj Entry {
    has name: str,
        score: int,
        day: str;
}

obj Scores {
    has entries: list[Entry] = [];

    def qualifies(score: int) -> bool;
    def add(row: Entry) -> int;
    def to_text -> str;
}

def scores_from_text(text: str) -> Scores;
def scores_path -> str;
def load_scores(path: str) -> Scores;
def save_scores(scores: Scores, path: str) -> bool;
