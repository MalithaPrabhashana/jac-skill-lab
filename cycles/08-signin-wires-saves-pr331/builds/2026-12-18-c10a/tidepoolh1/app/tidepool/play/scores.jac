"""The five best scores, each with its name and date, and the text form a file keeps them in."""

glob BOARD_SIZE: int = 5;

obj Score {
    has name: str = "",
        points: int = 0,
        day: str = "";
}

obj HighScores {
    has entries: list[Score] = [],
        dirty: bool = False;

    def qualifies(points: int) -> bool;

    def add(name: str, points: int, day: str);

    def encode -> str;
}

def decode(text: str) -> HighScores;
