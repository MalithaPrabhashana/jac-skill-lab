"""The file the best scores are kept in between runs: read when the game starts, written when a score is added."""

glob SCORE_FILE: str = "tidepool-scores.txt";

def read_scores -> str;

def write_scores(text: str);
