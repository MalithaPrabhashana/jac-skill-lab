impl Scores.qualifies(score: int) -> bool {
    if score <= 0 {
        return False;
    }
    return len(self.entries) < MAX_SCORES or score > self.entries[-1].score;
}

impl Scores.add(name: str, score: int, date: str) -> int {
    if not self.qualifies(score) {
        return -1;
    }
    rank = 0;
    while rank < len(self.entries) and self.entries[rank].score >= score {
        rank += 1;
    }
    self.entries.insert(rank, Entry(name=clean_name(name), score=score, date=date));
    self.entries = self.entries[:MAX_SCORES];
    return rank;
}

impl Scores.to_text -> str {
    return "".join([f"{e.name}|{e.score}|{e.date}\n" for e in self.entries]);
}

impl Scores.save(path: str) -> bool {
    try {
        folder = os.path.dirname(path);
        if folder != "" {
            os.makedirs(folder, exist_ok=True);
        }
        with open(path, "w") as out {
            out.write(self.to_text());
        }
        return True;
    } except OSError {
        return False;
    }
}

impl Scores.from_text(text: str) -> Scores {
    table = Scores();
    for line in text.splitlines() {
        parts = line.strip().split("|");
        if len(parts) != 3 {
            continue;
        }
        try {
            table.add(parts[0], int(parts[1]), parts[2]);
        } except ValueError {
            continue;
        }
    }
    return table;
}

impl Scores.load(path: str) -> Scores {
    try {
        with open(path) as src {
            return Scores.from_text(src.read());
        }
    } except OSError {
        return Scores();
    }
}

impl clean_name(name: str) -> str {
    letters = "".join([c for c in name.upper() if "A" <= c and c <= "Z"]);
    return (letters + "___")[:3];
}

impl scores_path -> str {
    chosen = os.environ.get("TIDEPOOL_SCORES", "");
    if chosen != "" {
        return chosen;
    }
    home = os.environ.get("HOME", "");
    if home == "" {
        home = os.environ.get("USERPROFILE", "");
    }
    if home == "" {
        return "tidepool_scores.txt";
    }
    return os.path.join(home, ".tidepool", "scores.txt");
}
