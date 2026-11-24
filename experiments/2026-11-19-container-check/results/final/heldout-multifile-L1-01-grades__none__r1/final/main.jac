import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for s in students {
        g = letter_for(s.points);
        counts[g] = counts.get(g, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    students = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Cara", points=58),
        Student(name="Dan", points=91),
    ];
    print("Tally:", tally(students));
    print("Honor roll:", honor_roll(students));
}
