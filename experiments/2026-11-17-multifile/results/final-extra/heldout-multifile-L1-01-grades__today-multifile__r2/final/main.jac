import from scoring.letters { Grade, Student, letter_for, honor_roll }

def tally(students: list[Student]) -> dict[Grade, int] {
    result: dict[Grade, int] = {};
    for s in students {
        g: Grade = letter_for(s.points);
        if g in result {
            result[g] += 1;
        } else {
            result[g] = 1;
        }
    }
    return result;
}

with entry:__main__ {
    students: list[Student] = [
        Student(name="Alice", points=95),
        Student(name="Bob", points=82),
        Student(name="Carol", points=71),
        Student(name="Dan", points=60),
        Student(name="Eve", points=45),
    ];
    print(tally(students));
    print(honor_roll(students));
}
