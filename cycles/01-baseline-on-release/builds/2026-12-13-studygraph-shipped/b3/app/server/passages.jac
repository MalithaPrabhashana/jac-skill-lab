import math;
import re;

obj Passage {
    has note: int,
        text: str;
}

glob COMMON: set[str] = set(
    ("a an and are as at be but by can could did do does for from had has have how i if in into is "
        "it its me my of on or our should so some tell than that the their them then there these "
        "they this to us was we were what when where which who why will with would you your about "
        "explain describe mean means").split(),
);

def words(text: str) -> list[str];

def singular(word: str) -> str;

def keys(name: str) -> set[str];

def pieces(text: str, most: int) -> list[str];

def best(given: list[Passage], query: str, budget: int) -> list[Passage];
