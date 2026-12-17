impl parse_scores(text: str) -> list[Score] {
    found: list[Score] = [];
    for line in text.splitlines() {
        parts = line.split("|");
        if len(parts) == 3 {
            try {
                found.append(Score(name=parts[0], score=int(parts[1]), date=parts[2]));
            } except ValueError {}
        }
    }
    best: list[Score] = [];
    for item in found {
        best = add_score(best, item);
    }
    return best;
}

impl format_scores(best: list[Score]) -> str {
    lines: list[str] = [];
    for item in best {
        lines.append(f"{item.name}|{item.score}|{item.date}");
    }
    return "\n".join(lines);
}

impl makes_table(best: list[Score], score: int) -> bool {
    if score <= 0 {
        return False;
    }
    if len(best) < BEST_COUNT {
        return True;
    }
    return score > best[len(best) - 1].score;
}

impl add_score(best: list[Score], item: Score) -> list[Score] {
    out: list[Score] = [];
    placed = False;
    for old in best {
        if not placed and item.score > old.score {
            out.append(item);
            placed = True;
        }
        out.append(old);
    }
    if not placed {
        out.append(item);
    }
    return out[0:BEST_COUNT];
}
