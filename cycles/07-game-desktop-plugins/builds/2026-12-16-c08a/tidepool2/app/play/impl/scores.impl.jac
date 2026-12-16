impl Scores.qualifies(score: int) -> bool {
    if score <= 0 {
        return False;
    }
    return len(self.entries) < TABLE_SIZE or score > self.entries[-1].score;
}

impl Scores.add(row: Entry) -> int {
    if not self.qualifies(row.score) {
        return -1;
    }
    at = len(self.entries);
    for (i, held) in enumerate(self.entries) {
        if row.score > held.score {
            at = i;
            break;
        }
    }
    self.entries.insert(at, row);
    self.entries = self.entries[:TABLE_SIZE];
    return at;
}

impl Scores.to_text -> str {
    rows = [{"name": e.name, "score": e.score, "day": e.day} for e in self.entries];
    return json.dumps(rows, indent=1);
}

impl scores_from_text(text: str) -> Scores {
    table = Scores();
    try {
        rows: list[any] = json.loads(text);
        for row in rows {
            held: dict[str, any] = row;
            name: str = held["name"];
            score: int = held["score"];
            day: str = held["day"];
            table.entries.append(Entry(name=name[:3].upper(), score=score, day=day));
        }
    } except (ValueError, TypeError, KeyError) {
        return Scores();
    }
    table.entries = sorted(table.entries, key=lambda (e: Entry) -> int { -e.score })[:TABLE_SIZE];
    return table;
}

impl scores_path -> str {
    home = os.environ.get("HOME", "");
    if home == "" {
        return SCORES_FILE;
    }
    return os.path.join(home, "." + SCORES_FILE);
}

impl load_scores(path: str) -> Scores {
    try {
        with open(path) as f {
            return scores_from_text(f.read());
        }
    } except OSError {
        return Scores();
    }
}

impl save_scores(scores: Scores, path: str) -> bool {
    try {
        with open(path, "w") as f {
            f.write(scores.to_text());
        }
        return True;
    } except OSError {
        return False;
    }
}
