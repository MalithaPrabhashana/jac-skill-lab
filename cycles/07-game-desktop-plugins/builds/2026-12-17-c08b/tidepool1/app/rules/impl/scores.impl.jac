impl Board.qualifies(score: int) -> bool {
    if score <= 0 {
        return False;
    }
    if len(self.entries) < BOARD_SIZE {
        return True;
    }
    return score > self.entries[-1].score;
}

impl Board.add(row: Entry) -> int {
    at = len(self.entries);
    for (i, held) in enumerate(self.entries) {
        if row.score > held.score {
            at = i;
            break;
        }
    }
    if at >= BOARD_SIZE {
        return -1;
    }
    self.entries.insert(at, row);
    self.entries = self.entries[:BOARD_SIZE];
    return at;
}

impl Board.encode -> str {
    return "".join([f"{e.name}|{e.score}|{e.day}\n" for e in self.entries]);
}

impl decode_board(text: str) -> Board {
    board = Board();
    for line in text.splitlines() {
        parts = line.strip().split("|");
        if len(parts) != 3 {
            continue;
        }
        name = parts[0].strip().upper();
        if len(name) != 3 or not name.isalpha() or not parts[1].strip().isdigit() {
            continue;
        }
        board.add(Entry(name=name, score=int(parts[1].strip()), day=parts[2].strip()));
    }
    return board;
}

impl load_board(path: str) -> Board {
    if not path {
        return Board();
    }
    try {
        with open(path) as f {
            return decode_board(f.read());
        }
    } except OSError {
        return Board();
    }
}

impl save_board(board: Board, path: str) {
    if not path {
        return;
    }
    try {
        with open(path, "w") as f {
            f.write(board.encode());
        }
    } except OSError {
        return;
    }
}

impl scores_path -> str {
    named = os.environ.get("TIDEPOOL_SCORES", "");
    if named {
        return named;
    }
    home = os.environ.get("HOME", "");
    if home {
        return join(home, ".tidepool_scores");
    }
    return "tidepool_scores.txt";
}

impl today -> str {
    offset = os.environ.get("TIDEPOOL_UTC_OFFSET", "");
    if offset.lstrip("-").isdigit() {
        moment = time.time() + int(offset) * 60;
        return datetime.fromtimestamp(moment, timezone.utc).date().isoformat();
    }
    return date.today().isoformat();
}
