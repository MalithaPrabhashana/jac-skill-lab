import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for student in students {
        grade = letter_for(student.points);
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
        Student(name="Dave", points=55),
        Student(name="Eve", points=91)
    ];
    print("Tally:", tally(students));
    print("Honor roll:", honor_roll(students));
}
