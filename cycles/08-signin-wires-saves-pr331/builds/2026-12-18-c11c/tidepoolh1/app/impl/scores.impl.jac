impl top(table: list[Score]) -> list[Score] {
    best = sorted(table, key=lambda (s: Score) -> int { -s.points });
    return best[:TABLE_SIZE];
}

impl qualifies(table: list[Score], points: int) -> bool {
    if points <= 0 {
        return False;
    }
    if len(table) < TABLE_SIZE {
        return True;
    }
    return points > table[len(table) - 1].points;
}

impl insert(table: list[Score], added: Score) -> list[Score] {
    return top(table + [added]);
}

impl encode(table: list[Score]) -> str {
    return "\n".join([f"{s.name}|{s.points}|{s.when}" for s in table]);
}

impl decode(text: str) -> list[Score] {
    found: list[Score] = [];
    for line in text.splitlines() {
        parts = line.split("|");
        if len(parts) == 3 and parts[1].isdigit() {
            found.append(Score(name=parts[0][:3], points=int(parts[1]), when=parts[2]));
        }
    }
    return top(found);
}
