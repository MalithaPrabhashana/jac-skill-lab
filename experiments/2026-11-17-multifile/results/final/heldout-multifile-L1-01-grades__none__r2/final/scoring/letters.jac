enum Grade {
    A,
    B,
    C,
    D,
    F
}

obj Student {
    has name: str;
    has points: int;
}

def letter_for(points: int) -> Grade {
    if (points < 0) or (points > 100) {
        raise ValueError("points must be between 0 and 100");
    }
    if points >= 90 {
        return Grade.A;
    } elif points >= 80 {
        return Grade.B;
    } elif points >= 70 {
        return Grade.C;
    } elif points >= 60 {
        return Grade.D;
    } else {
        return Grade.F;
    }
}

def honor_roll(students: list[Student]) -> list[str] {
    names: list[str] = [];
    for student in students {
        if letter_for(student.points) == Grade.A {
            names.append(student.name);
        }
    }
    return sorted(names);
}
