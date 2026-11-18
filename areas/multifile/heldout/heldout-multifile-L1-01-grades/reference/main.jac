"""Exam grading demo."""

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
    cls = [
        Student(name="Ana", points=95),
        Student(name="Bo", points=82),
        Student(name="Cy", points=91)
    ];
    print(honor_roll(cls));
    print(tally(cls));
}
