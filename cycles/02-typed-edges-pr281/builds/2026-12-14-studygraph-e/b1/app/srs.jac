"""The spaced repetition rule: how a quiz score changes a concept's mastery and next review, and which concepts come first."""

import datetime;

obj Review {
    has mastery: float,
        streak: int,
        interval: int,
        due: str;
}

obj SrsItem {
    has mastery: float,
        reviews: int,
        due: str;
}

def next_review(
    mastery: float, reviews: int, streak: int, interval: int, score: float, on: str
) -> Review;

def is_due_item(item: SrsItem, on: str) -> bool;

def pick_order(items: list[SrsItem], on: str, count: int) -> list[int];

def band_of(mastery: float, reviews: int) -> str;
