import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for s in students {
        grade: Grade = letter_for(s.points);
        counts[grade] = counts.get(grade, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    students: list[Student] = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Carol", points=71),
        Student(name="Dave", points=58),
        Student(name="Eve", points=91),
    ];

    print(f"Honor roll: {honor_roll(students)}");

    counts: dict[Grade, int] = tally(students);
    for g in counts {
        print(f"{g.name}: {counts[g]}");
    }
}
