import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    counts: dict[Grade, int] = {};
    for s in students {
        g: Grade = letter_for(s.points);
        if g in counts {
            counts[g] += 1;
        } else {
            counts[g] = 1;
        }
    }
    return counts;
}

with entry:__main__ {
    students: list[Student] = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Carl", points=58),
        Student(name="Dana", points=91)
    ];

    print("Honor roll:", honor_roll(students));

    counts: dict[Grade, int] = tally(students);
    for g in counts {
        print(f"{g.name}: {counts[g]}");
    }
}
