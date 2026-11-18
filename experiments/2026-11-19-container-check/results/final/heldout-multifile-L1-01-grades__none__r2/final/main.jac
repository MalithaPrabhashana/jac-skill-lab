import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for student in students {
        grade = letter_for(student.points);
        counts[grade] = counts.get(grade, 0) + 1;
    }
    return counts;
}

with entry:__main__ {
    students = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Cara", points=58),
        Student(name="Dave", points=91),
    ];
    roll = honor_roll(students);
    counts = tally(students);
    print("Honor roll:", roll);
    for (grade, count) in counts.items() {
        print(f"{grade.name}: {count}");
    }
}
