import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for s in students {
        grade = letter_for(s.points);
        if grade in counts {
            counts[grade] = counts[grade] + 1;
        } else {
            counts[grade] = 1;
        }
    }
    return counts;
}

with entry:__main__ {
    students = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Carl", points=58),
        Student(name="Dana", points=91),
    ];

    print(f"Honor roll: {honor_roll(students)}");
    print(f"Tally: {tally(students)}");
}
