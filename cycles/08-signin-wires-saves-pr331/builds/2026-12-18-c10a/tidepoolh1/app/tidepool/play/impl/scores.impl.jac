impl HighScores.qualifies(points: int) -> bool {
    if points <= 0 {
        return False;
    }
    if len(self.entries) < BOARD_SIZE {
        return True;
    }
    return points > self.entries[-1].points;
}

impl HighScores.add(name: str, points: int, day: str) {
    self.entries.append(Score(name=name, points=points, day=day));
    self.entries = sorted(self.entries, key=lambda (e: Score) -> int { -e.points })[0:BOARD_SIZE];
    self.dirty = True;
}

impl HighScores.encode -> str {
    return "\n".join([f"{e.name} {e.points} {e.day}" for e in self.entries]);
}

impl decode(text: str) -> HighScores {
    board = HighScores();
    for line in text.splitlines() {
        parts = line.split(" ");
        if len(parts) == 3 and parts[1].isdigit() {
            board.entries.append(Score(name=parts[0], points=int(parts[1]), day=parts[2]));
        }
    }
    board.entries = sorted(board.entries, key=lambda (e: Score) -> int { -e.points })[0:BOARD_SIZE];
    return board;
}
