"""The best five scores: their entries, how they are kept as text, and whether a score makes the table."""

glob BEST_COUNT: int = 5;

obj Score {
    has name: str,
        score: int,
        date: str;
}

def parse_scores(text: str) -> list[Score];

def format_scores(best: list[Score]) -> str;

def makes_table(best: list[Score], score: int) -> bool;

def add_score(best: list[Score], item: Score) -> list[Score];
