"""The best five scores, each with a three-letter name and its date, and the file they are kept in between runs."""

import os;
import time;
import from datetime { date, datetime, timezone }
import from os.path { join }

glob BOARD_SIZE: int = 5;

obj Entry {
    has name: str,
        score: int,
        day: str;
}

obj Board {
    has entries: list[Entry] = [];

    def qualifies(score: int) -> bool;
    def add(row: Entry) -> int;
    def encode -> str;
}

def decode_board(text: str) -> Board;
def load_board(path: str) -> Board;
def save_board(board: Board, path: str);
def scores_path -> str;
def today -> str;
