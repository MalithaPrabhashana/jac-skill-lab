enum Grade { A, B, C, D, F }

obj Student {
    has name: str;
    has points: int;
}

def letter_for(points: int) -> Grade {
    if points < 0 or points > 100 {
        raise ValueError("points out of range");
    }
    if points >= 90 {
        return Grade.A;
    }
    if points >= 80 {
        return Grade.B;
    }
    if points >= 70 {
        return Grade.C;
    }
    if points >= 60 {
        return Grade.D;
    }
    return Grade.F;
}

def honor_roll(students: list[Student]) -> list[str] {
    names: list[str] = [s.name for s in students if letter_for(s.points) == Grade.A];
    return sorted(names);
}
