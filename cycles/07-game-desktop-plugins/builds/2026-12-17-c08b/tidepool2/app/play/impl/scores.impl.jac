impl HighScores.qualifies(score: int) -> bool {
    if score <= 0 {
        return False;
    }
    return len(self.entries) < KEEP or score > self.entries[-1].score;
}

impl HighScores.add(row: ScoreEntry) -> int {
    if not self.qualifies(row.score) {
        return -1;
    }
    at = len(self.entries);
    for (i, old) in enumerate(self.entries) {
        if row.score > old.score {
            at = i;
            break;
        }
    }
    self.entries.insert(at, row);
    self.entries = self.entries[:KEEP];
    return at;
}

impl HighScores.to_text -> str {
    rows: list[dict[str, any]] = [
        {"name": e.name, "score": e.score, "date": e.day}
        for e in self.entries
    ];
    return json.dumps(rows, indent=1);
}

impl HighScores.save -> bool {
    if not self.path {
        return False;
    }
    try {
        with open(self.path, "w") as out {
            out.write(self.to_text());
        }
        return True;
    } except OSError {
        return False;
    }
}

impl scores_from_text(text: str) -> list[ScoreEntry] {
    found: list[ScoreEntry] = [];
    try {
        rows: any = json.loads(text);
        if not isinstance(rows, list) {
            return found;
        }
        for row in rows {
            if isinstance(row, dict) {
                name = clean_name(str(row.get("name", "")));
                points = row.get("score", 0);
                if isinstance(points, int) and points > 0 and len(name) == NAME_LEN {
                    found.append(ScoreEntry(name=name, score=points, day=str(row.get("date", ""))));
                }
            }
        }
    } except ValueError {
        return [];
    }
    found.sort(key=lambda (e: ScoreEntry) -> int { -e.score });
    return found[:KEEP];
}

impl load_scores(path: str) -> HighScores {
    board = HighScores(path=path);
    if path and os.path.exists(path) {
        try {
            with open(path) as src {
                board.entries = scores_from_text(src.read());
            }
        } except OSError {
            board.entries = [];
        }
    }
    return board;
}

impl today -> str {
    offset = os.environ.get("TIDEPOOL_UTC_OFFSET", "");
    if offset {
        try {
            moved = datetime.now(timezone.utc) + timedelta(minutes=int(offset));
            return moved.date().isoformat();
        } except ValueError {
            return date.today().isoformat();
        }
    }
    return date.today().isoformat();
}

impl clean_name(text: str) -> str {
    return "".join([c for c in text.upper() if "A" <= c and c <= "Z"])[:NAME_LEN];
}
