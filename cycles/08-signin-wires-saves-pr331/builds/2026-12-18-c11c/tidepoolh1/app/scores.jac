"""The best scores: each with its name and date, the table of the best five, and the text the table is kept as."""

glob TABLE_SIZE: int = 5;

obj Score {
    has name: str,
        points: int,
        when: str;
}

def top(table: list[Score]) -> list[Score];

def qualifies(table: list[Score], points: int) -> bool;

def insert(table: list[Score], added: Score) -> list[Score];

def encode(table: list[Score]) -> str;

def decode(text: str) -> list[Score];
