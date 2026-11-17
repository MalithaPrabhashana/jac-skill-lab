import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for student in students {
        grade: Grade = letter_for(student.points);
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
        Student(name="Carol", points=71),
        Student(name="Dan", points=58),
    ];
    print(honor_roll(students));
    print(tally(students));
}
